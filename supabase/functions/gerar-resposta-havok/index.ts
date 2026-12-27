// @ts-ignore
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
// @ts-ignore
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import {
  compactThreadSummary,
  contextDomains,
  localWeekStart,
  mergeWeekPlan,
  normalizeOptionalResponseFields,
  type HavokAction,
  type HavokIntent,
  type HavokResponseV2,
  responseIntentConstraint,
  routeIntent,
  shouldRefreshThreadSummary,
  validateNutritionSnapshot,
  validateResponseV2,
  whoopDailySelect,
} from "./havok_v2.ts";
import {
  analyticsV3EnabledFor,
  deviceContextWithinLimit,
  prepareHavokContext,
} from "./analytics/havok_v3.ts";
import {
  historyForTurn,
  type HistoryRow,
  rowsForSummary,
} from "./analytics/garmin.ts";
import { buildSystemPrompt, buildUserPrompt } from "./system_prompt.ts";
import { verifyRevenueCatReconciliation } from "../apple-revenuecat-migration/revenuecat_verifier.ts";
import { decideQuota, localDayStartUtc, sanitizeOffset, type RevenueCatCheck } from "./quota.ts";
import { ARTIFACTS_V2_PROMPT, exerciseNames, normalizeRecipe, validateImage, type ImageInput } from "./artifacts_v2.ts";
import {
  composeGarminInsight,
  GARMIN_INTERNAL_MODEL_NOTE,
  GARMIN_INTERNAL_PURPOSE,
  garminInternalEnvGate,
  garminInternalGate,
  type GarminInternalReason,
} from "./analytics/garmin_internal.ts";
import { garminReads, workoutPageReader } from "./analytics/readers.ts";
import { composeGarminAnswer, composeGarminStatus, detectGarminQuestion } from "./analytics/garmin_answer.ts";
import { parseAllowlist } from "./analytics/havok_v3.ts";
import {
  contextGuide,
  DEFAULT_TIMEZONE,
  systemExtras,
  temporalContext,
  workoutCoverage,
} from "./context_policy.ts";
import {
  currentMemories,
  filterMemoryProposals,
  type MemoryProposal,
  memoryFormationEnabled,
  persistMemories,
} from "./memory_policy.ts";
import {
  errorBody,
  parseModelJson,
  repairResponseV2,
  v2FailureField,
} from "./response_repair.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};
const model = "claude-haiku-4-5-20251001";
async function optional<T>(
  work: () => PromiseLike<{ data: T | null; error: unknown }>,
): Promise<T | null> {
  try {
    const result = await work();
    return result.error ? null : result.data;
  } catch (_) {
    return null;
  }
}

async function askClaude(
  prompt: string,
  locale: string,
  extraSystem = "",
  image?: ImageInput,
): Promise<string> {
  const apiKey = Deno.env.get("ANTHROPIC_API_KEY");
  if (!apiKey) throw new Error("ANTHROPIC_API_KEY não configurada.");
  const response = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "anthropic-version": "2023-06-01",
      "x-api-key": apiKey,
    },
    body: JSON.stringify({
      model,
      max_tokens: 2000,
      system: buildSystemPrompt(locale, extraSystem),
      messages: [{
        role: "user",
        content: image
          ? [
            { type: "image", source: { type: "base64", media_type: image.mediaType, data: image.data } },
            { type: "text", text: prompt },
          ]
          : prompt,
      }],
    }),
  });
  if (!response.ok) throw new Error(`Anthropic HTTP ${response.status}`);
  const data = await response.json();
  if (!data.content?.[0]?.text) throw new Error("Resposta vazia.");
  return data.content[0].text;
}

/** BLDR CLUB direto no RevenueCat (segunda checagem antes de bloquear). */
async function revenueCatActive(userId: string): Promise<RevenueCatCheck> {
  const secretApiKey = Deno.env.get("REVENUECAT_SECRET_API_KEY") ?? "";
  const projectId = Deno.env.get("REVENUECAT_PROJECT_ID") ?? "";
  const entitlementResourceId = Deno.env.get("REVENUECAT_BLDR_CLUB_ENTITLEMENT_ID") ?? "";
  if (!secretApiKey || !projectId || !entitlementResourceId) return "unavailable";
  const result = await verifyRevenueCatReconciliation({
    secretApiKey,
    projectId,
    customerId: userId,
    entitlementResourceId,
  });
  if (result.state === "ACTIVE_ENTITLEMENT") return "active";
  if (result.state === "INACTIVE_ENTITLEMENT" || result.state === "NO_PURCHASE_EVIDENCE") return "inactive";
  return "unavailable";
}

function deviceContext(raw: unknown): Record<string, unknown> {
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) return {};
  const input = raw as Record<string, unknown>;
  const health = input.appleHealth;
  // HealthKit remains device-local. The caller may opt in to this bounded snapshot.
  const nutrition = input.nutrition;
  const nutritionSnapshot = validateNutritionSnapshot(
    input.nutritionSnapshot ?? input.nutrition,
  );
  return {
    ...(health && typeof health === "object" && !Array.isArray(health)
      ? { appleHealth: health }
      : {}),
    // The diary is stored in Firestore and is not mirrored into Supabase. Only
    // the already-calculated current summary is accepted — never raw meals.
    ...(nutritionSnapshot ? { nutritionSummary: nutritionSnapshot } : {}),
  };
}

/** Plano desta semana: recorrente + ajustes da semana (fuso do usuário). */
async function weekPlan(
  client: any,
  userId: string,
): Promise<{ plan: any[] | null; timezone: string | null }> {
  const [recurring, profile] = await Promise.all([
    optional(() =>
      client.from("weekly_plan_days").select(
        "dia_semana, template_id, template_name, tipo, source",
      ).eq("user_id", userId).order("dia_semana")
    ),
    optional(() =>
      client.from("user_profiles").select("timezone").eq("id", userId)
        .maybeSingle()
    ),
  ]);
  const timezone = (profile as any)?.timezone ?? null;
  const weekStart = localWeekStart(new Date(), timezone ?? DEFAULT_TIMEZONE);
  const overrides = await optional(() =>
    client.from("weekly_plan_overrides").select(
      "dia_semana, template_id, template_name, tipo, source",
    ).eq("user_id", userId).eq("week_start", weekStart).order("dia_semana")
  );
  // QA 01: null = leitura falhou (≠ sem plano).
  const plan = recurring == null ? null : mergeWeekPlan(
    recurring as any[],
    (overrides as any[] | null) ?? [],
  );
  return { plan, timezone };
}

async function lastCompleted(client: any, table: string, userId: string) {
  const row: any = await optional(() =>
    client.from(table).select("completed_at").eq("user_id", userId)
      .not("completed_at", "is", null).order("completed_at", { ascending: false })
      .limit(1).maybeSingle()
  );
  return row?.completed_at ?? null;
}

function workoutAnalytics(sessions: any[], sets: any[], plan: any[]) {
  const completedSets = sets.filter((set) => set.completed_at != null);
  const totalVolume = completedSets.reduce((total, set) =>
    total +
    (Number(set.weight_kg) || 0) * (Number(set.reps) || 0), 0);
  const totalDurationSeconds = sessions.reduce(
    (total, session) => total + (Number(session.total_duration_seconds) || 0),
    0,
  );
  const byExercise = new Map<
    string,
    { name: string; volume: number; bestE1rm: number; sets: number }
  >();
  for (const set of completedSets) {
    const exercise = set.exercises ?? {};
    const id = set.exercise_id ?? set.exercise_db_id;
    if (!id) continue;
    const current = byExercise.get(id) ??
      { name: exercise.name ?? "Exercício", volume: 0, bestE1rm: 0, sets: 0 };
    const reps = Number(set.reps) || 0;
    const weight = Number(set.weight_kg) || 0;
    current.volume += weight * reps;
    current.sets += 1;
    current.bestE1rm = Math.max(current.bestE1rm, weight * (1 + reps / 30));
    byExercise.set(id, current);
  }
  const muscleExposure: Record<string, number> = {};
  for (const set of completedSets) {
    const muscle = set.exercises?.primary_muscle_group;
    if (typeof muscle === "string" && muscle) {
      muscleExposure[muscle] = (muscleExposure[muscle] ?? 0) + 1;
    }
  }
  return {
    frequencyLast28Days: sessions.length,
    recentSessionCount: sessions.length,
    completedSets: completedSets.length,
    volumeKg: Math.round(totalVolume * 100) / 100,
    totalDurationSeconds,
    averageDurationMinutes: sessions.length
      ? Math.round(totalDurationSeconds / sessions.length / 60)
      : null,
    exerciseProgress: [...byExercise.entries()].slice(0, 12).map((
      [exerciseId, value],
    ) => ({
      exerciseId,
      ...value,
      bestE1rm: Math.round(value.bestE1rm * 10) / 10,
    })),
    muscleExposure,
    currentWeeklyPlan: plan,
    source: "user_workouts/workout_exercise_sets",
  };
}

async function contextFor(
  client: any,
  userId: string,
  intent: HavokIntent,
  local: Record<string, unknown>,
) {
  const domains = new Set(contextDomains(intent));
  const context: Record<string, unknown> = { domains: [...domains] };
  // QA 01: data local, plano de hoje e fuso em TODO turno.
  const week = await weekPlan(client, userId);
  const temporal = temporalContext(new Date(), week.timezone);
  let goalsForGuide: Record<string, unknown> | null = null;
  if (domains.has("user") || domains.has("nutrition")) {
    const profile: any = await optional(() =>
      client.from("user_profiles").select("onboarding_data, target_weight_kg")
        .eq("id", userId).maybeSingle()
    );
    const goals =
      profile?.onboarding_data && typeof profile.onboarding_data === "object"
        ? profile.onboarding_data
        : {};
    goalsForGuide = goals;
    if (profile) {
      context.user = {
        goals,
        targetWeightKg: profile.target_weight_kg ?? null,
      };
    }
    if (domains.has("nutrition")) {
      context.nutrition = {
        targets: {
          calories: goals.target_calories ?? null,
          protein: goals.target_protein ?? null,
          carbs: goals.target_carbs ?? null,
          fat: goals.target_fat ?? null,
        },
        summary: local.nutritionSummary ?? null,
      };
    }
  }
  if (domains.has("workout")) {
    const since = new Date(Date.now() - 28 * 86400000).toISOString();
    const sessions = await optional(() =>
      client.from("user_workouts").select(
        "id, name, started_at, completed_at, total_duration_seconds",
      ).eq("user_id", userId).not("completed_at", "is", null).gte(
        "completed_at",
        since,
      ).order("completed_at", { ascending: false }).limit(40)
    ) as any[] | null;
    const workoutIds = (sessions ?? []).map((session) => session.id).filter(
      Boolean,
    );
    const [sets, lastFree, lastClub] = await Promise.all([
      workoutIds.length
        ? optional(() =>
          client.from("workout_exercise_sets").select(
            "exercise_id, exercise_db_id, reps, weight_kg, completed_at, exercises(name, primary_muscle_group)",
          ).in("user_workout_id", workoutIds).limit(500)
        )
        : Promise.resolve([]),
      lastCompleted(client, "user_workouts", userId),
      lastCompleted(client, "club_user_workouts", userId),
    ]);
    const plan = week.plan;
    context.workout = {
      recentSessions: sessions ?? [],
      source: "user_workouts",
      coverage: workoutCoverage(sessions, lastFree, lastClub, false),
    };
    context.workoutAnalytics = workoutAnalytics(
      sessions ?? [],
      (sets as any[] | null) ?? [],
      (plan as any[] | null) ?? [],
    );
  }
  if (domains.has("progress")) {
    const measurements = await optional(() =>
      client.from("user_measurements").select(
        "measurement_type, value, measured_at",
      ).eq("user_id", userId).order("measured_at", { ascending: false }).limit(
        16,
      )
    );
    context.progress = { measurements: measurements ?? [] };
  }
  if (domains.has("whoop")) {
    const daily = await optional(() =>
      client.schema("bldr_club").from("whoop_daily_data").select(
        whoopDailySelect,
      ).eq("user_id", userId).order("date", { ascending: false }).limit(7)
    ) as any[] | null;
    context.whoop = {
      daily: daily ?? [],
      freshness: daily?.[0]?.synced_at ?? null,
    };
  }
  if (domains.has("activities")) {
    const activities = await optional(() =>
      client.from("wearable_activities").select(
        "provider, activity_type, started_at, ended_at, strain, average_heart_rate, calories, status",
      ).eq("user_id", userId).eq("provider", "whoop").neq("status", "deleted")
        .order("started_at", { ascending: false }).limit(10)
    );
    context.whoopActivities = activities ?? [];
  }
  if (domains.has("memory")) {
    const memories = await optional(() =>
      client.schema("bldr_club").from("havok_memories").select(
        "category, memory_key, value, updated_at",
      ).eq("user_id", userId).eq("active", true).order("updated_at", {
        ascending: false,
      }).limit(30)
    );
    // BL-43: objetivo com prazo vencido sai do contexto (não é apagado).
    context.memories = currentMemories(memories as any[] | null, temporal.localDate) ?? [];
  }
  if (Object.keys(local).length > 0) context.device = local;
  context.contextGuide = contextGuide({
    temporal,
    plan: week.plan,
    goals: goalsForGuide,
    memories: context.memories,
  });
  return context;
}

async function resolveWorkout(
  client: any,
  artifact: HavokResponseV2["artifact"],
): Promise<HavokResponseV2["artifact"] | null> {
  if (!artifact || artifact.type !== "workout") return artifact;
  const exercises =
    (artifact.data.exercicios ?? artifact.data.exercises) as unknown[];
  if (!Array.isArray(exercises) || exercises.length > 12) return null;
  const canonical: Record<string, unknown>[] = [];
  for (const raw of exercises) {
    if (!raw || typeof raw !== "object" || Array.isArray(raw)) return null;
    const entry = raw as Record<string, unknown>;
    const exerciseId = typeof entry.exercise_id === "string"
      ? entry.exercise_id
      : null;
    const name = typeof entry.nome === "string"
      ? entry.nome.trim()
      : typeof entry.name === "string"
      ? entry.name.trim()
      : "";
    let found: any = null;
    if (exerciseId) {
      found = await optional(() =>
        client.from("exercises").select("id, name, exercise_db_id").eq(
          "id",
          exerciseId,
        ).maybeSingle()
      );
    }
    const searchEn = typeof entry.search_en === "string" ? entry.search_en.trim() : "";
    if (!found && searchEn) {
      found = await optional(() =>
        client.from("exercises").select("id, name, exercise_db_id").ilike("name", searchEn).limit(2).maybeSingle()
      );
    }
    if (!found && name) {
      found = await optional(() =>
        client.from("exercises").select("id, name, exercise_db_id").ilike(
          "name",
          name,
        ).limit(2).maybeSingle()
      );
    }
    const names = exerciseNames(entry);
    if (!found?.id) {
      if (!names.nameLocalized) return null;
      canonical.push({
        ...entry,
        nome: names.nameLocalized,
        name_localized: names.nameLocalized,
        search_en: names.searchEn,
        exercise_id: null,
        exercise_db_id: null,
        resolution: "UNRESOLVED",
      });
      continue;
    }
    canonical.push({
      name_localized: names.nameLocalized || found.name,
      search_en: names.searchEn,
      ...entry,
      nome: found.name,
      exercise_id: found.id,
      exercise_db_id: found.exercise_db_id ?? null,
      resolution: "RESOLVED",
    });
  }
  return {
    ...artifact,
    data: { ...artifact.data, canonical: true, exercicios: canonical },
  };
}

/** Resolves the only action that changes the workout artifact itself. The
 * model may suggest a name or ID, but the returned payload always contains
 * canonical exercise identities from BLDR's catalogue. */
async function resolveWorkoutActions(
  client: any,
  artifact: HavokResponseV2["artifact"],
  actions: HavokAction[],
): Promise<HavokAction[] | null> {
  if (!artifact || artifact.type !== "workout") {
    return actions.filter((action) =>
      ![
        "START_WORKOUT",
        "SAVE_WORKOUT",
        "ADD_WORKOUT_TO_PLAN",
        "REPLACE_EXERCISE",
      ].includes(action.type)
    );
  }
  const exercises =
    (artifact.data.exercicios ?? artifact.data.exercises) as Array<
      Record<string, unknown>
    >;
  const exerciseIds = new Set(
    exercises.map((exercise) => exercise.exercise_id).filter((
      id,
    ): id is string => typeof id === "string"),
  );
  const resolved: HavokAction[] = [];
  for (const action of actions) {
    if (
      ![
        "START_WORKOUT",
        "SAVE_WORKOUT",
        "ADD_WORKOUT_TO_PLAN",
        "REPLACE_EXERCISE",
      ].includes(action.type)
    ) continue;
    if (action.type !== "REPLACE_EXERCISE") {
      resolved.push({ ...action, payload: {} });
      continue;
    }
    const targetId = typeof action.payload.target_exercise_id === "string"
      ? action.payload.target_exercise_id
      : "";
    const requestedId =
      typeof action.payload.replacement_exercise_id === "string"
        ? action.payload.replacement_exercise_id
        : "";
    const requestedName = typeof action.payload.replacement_name === "string"
      ? action.payload.replacement_name.trim()
      : "";
    if (
      !targetId || !exerciseIds.has(targetId) ||
      (!requestedId && !requestedName)
    ) return null;
    const replacement: any = requestedId
      ? await optional(() =>
        client.from("exercises").select("id, name, exercise_db_id").eq(
          "id",
          requestedId,
        ).maybeSingle()
      )
      : await optional(() =>
        client.from("exercises").select("id, name, exercise_db_id").ilike(
          "name",
          requestedName,
        ).limit(2).maybeSingle()
      );
    if (!replacement?.id) return null;
    resolved.push({
      ...action,
      payload: {
        target_exercise_id: targetId,
        replacement_exercise_id: replacement.id,
        replacement_exercise_db_id: replacement.exercise_db_id ?? null,
        replacement_name: replacement.name,
      },
    });
  }
  return resolved;
}

async function refreshThreadSummary(
  client: any,
  threadId: string,
  userId: string,
) {
  const { count, error: countError } = await client.schema("bldr_club").from(
    "havok_messages",
  )
    .select("id", { count: "exact", head: true }).eq("thread_id", threadId);
  // Avoid summarizing every exchange. The first compacted summary happens at
  // 12 messages and then at six-message boundaries.
  if (countError || !count || !shouldRefreshThreadSummary(count)) return;
  const { data: rows, error } = await client.schema("bldr_club").from(
    "havok_messages",
  )
    .select("role, content, garmin_derived").eq("thread_id", threadId).order("created_at", {
      ascending: true,
    }).limit(32);
  if (error || !rows?.length) return;
  // Garmin Rev 2.5.1: o resumo é reenviado em todo turno, então nunca contém
  // respostas derivadas de dados Garmin (sobrevive à revogação).
  const summaryRows = rowsForSummary(rows);
  if (!summaryRows.length) return;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!serviceKey) return;
  const admin = createClient(Deno.env.get("SUPABASE_URL") ?? "", serviceKey);
  await admin.schema("bldr_club").from("havok_thread_summaries").upsert({
    thread_id: threadId,
    user_id: userId,
    summary: compactThreadSummary(summaryRows),
    source_message_count: count,
    updated_at: new Date().toISOString(),
  }, { onConflict: "thread_id" });
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  // A short, sanitized stage marker makes an authenticated production trace
  // diagnosable without recording a JWT, user identity, prompt or model output.
  let stage = "request";
  // F2: id por request nos logs e no corpo de erro (sem dados do usuário).
  const requestId = crypto.randomUUID();
  try {
    stage = "auth";
    const authorization = req.headers.get("Authorization");
    if (!authorization) {
      return new Response(
        JSON.stringify({ error: "Usuário não autenticado." }),
        {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }
    const client = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_ANON_KEY") ?? "",
      { global: { headers: { Authorization: authorization } } },
    );
    const { data: { user } } = await client.auth.getUser();
    if (!user) {
      return new Response(
        JSON.stringify({ error: "Usuário não autenticado." }),
        {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }
    stage = "request_body";
    const body = await req.json();
    const threadId = typeof body.threadId === "string" ? body.threadId : "";
    const message = typeof body.userMessage === "string"
      ? body.userMessage.trim()
      : "";
    const image = validateImage(body.image);
    if (image === null) {
      return new Response(errorBody("invalid_image", "Imagem inválida ou grande demais.", requestId, stage), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }
    if (!threadId || (!message && !image) || message.length > 4000) {
      throw new Error("Entrada inválida.");
    }
    const { data: thread } = await client.schema("bldr_club").from(
      "havok_threads",
    ).select("id").eq("id", threadId).eq("user_id", user.id).maybeSingle();
    if (!thread) {
      return new Response(JSON.stringify({ error: "Thread não encontrada." }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }
    // HAVOK v2: limite do plano grátis (3/dia), decidido aqui e nunca no app.
    stage = "daily_quota";
    const quotaKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    const quotaAdmin = quotaKey ? createClient(Deno.env.get("SUPABASE_URL") ?? "", quotaKey) : null;
    const tzOffset = sanitizeOffset(body.tzOffsetMinutes);
    const usageDay = localDayStartUtc(new Date(), tzOffset);
    const usageDate = new Date(usageDay.getTime() + tzOffset * 60000).toISOString().slice(0, 10);
    const quota = await decideQuota({
      subscriptions: async () => {
        if (!quotaAdmin) return null;
        const { data, error } = await quotaAdmin.from("user_subscriptions")
          .select("status, current_period_end, trial_end").eq("user_id", user.id);
        return error ? null : data;
      },
      countSince: async () => {
        if (!quotaAdmin) return null;
        const { data, error } = await quotaAdmin.schema("bldr_club").from("havok_daily_quota")
          .select("messages").eq("user_id", user.id).eq("usage_date", usageDate).maybeSingle();
        return error ? null : (data?.messages ?? 0);
      },
      revenueCat: () => revenueCatActive(user.id),
    }, tzOffset);
    if (!quota.allowed) {
      return new Response(JSON.stringify({
        error: "daily_limit_reached",
        message: "Limite diário do plano grátis atingido.",
        quota: { limit: quota.limit, used: quota.used, unlimited: false },
        requestId,
      }), { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } });
    }
    stage = "context";
    const intent = routeIntent(message || "foto de refeição");
    // Rollout restrito: flag global E allowlist server-side, pela identidade
    // do auth.getUser. Nada no payload do cliente participa da decisão.
    const v3 = analyticsV3EnabledFor((k) => Deno.env.get(k), user.id);
    const rawDevice = body.deviceContext ?? body.context;
    // V3: payload do aparelho acima do limite é descartado inteiro.
    const device = v3 && !deviceContextWithinLimit(rawDevice) ? {} : rawDevice;
    const [history, summary, legacyContext] = await Promise.all([
      optional(() =>
        client.schema("bldr_club").from("havok_messages").select(
          "role, content, garmin_derived",
        ).eq("thread_id", threadId).order("created_at", { ascending: false })
          .limit(20)
      ),
      optional(() =>
        client.schema("bldr_club").from("havok_thread_summaries").select(
          "summary",
        ).eq("thread_id", threadId).eq("user_id", user.id).maybeSingle()
      ),
      contextFor(
        client,
        user.id,
        intent,
        deviceContext(device),
      ),
    ]);
    if (v3) stage = "analytics_v3";
    const { context, extraSystem, telemetry, garminUsed } = await prepareHavokContext({
      enabled: v3,
      legacy: legacyContext,
      client,
      userId: user.id,
      intent,
      message,
      get: (k) => Deno.env.get(k),
    });
    // Só contagens/tempos: nada de métricas, ids ou texto do usuário.
    if (telemetry) console.log("havok analytics_v3", JSON.stringify(telemetry));
    // Garmin → BAE → HAVOK INTERNO: o gate só lê conexão/consentimento; as
    // métricas são lidas DEPOIS da chamada ao modelo e nunca entram no prompt.
    stage = "garmin_internal_gate";
    const garminQuestion = detectGarminQuestion(message);
    const garminEnv = {
      garminQuestion: garminQuestion != null,
      get: (k: string) => Deno.env.get(k),
      baeEnabled: v3,
      internalUser: parseAllowlist(Deno.env.get("HAVOK_ANALYTICS_V3_ALLOWLIST")).has(user.id),
      intent,
    };
    // Status da conexão: cliente de serviço só para status/permissões do
    // usuário autenticado (garmin_tokens não é legível por authenticated).
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    const statusClient = serviceKey ? createClient(Deno.env.get("SUPABASE_URL") ?? "", serviceKey) : undefined;
    const garminInternalReads = garminReads(client, user.id, GARMIN_INTERNAL_PURPOSE, statusClient);
    let garminInternal: GarminInternalReason = garminInternalEnvGate(garminEnv) ?? "allowed";
    if (garminInternal === "allowed") {
      try {
        const [conn, consent] = await Promise.all([garminInternalReads.connection(), garminInternalReads.consent()]);
        garminInternal = garminInternalGate(garminEnv, conn, consent);
      } catch (_) {
        garminInternal = "read_failure"; // fail-closed (ex.: migration 050 ausente)
      }
    }
    // Garmin Rev 2.5.1: respostas derivadas de Garmin só voltam ao modelo
    // quando o gate liberou Garmin neste turno (revogado → excluídas).
    const turnHistory = historyForTurn(history as HistoryRow[] | null, garminUsed);
    // deno-lint-ignore no-explicit-any
    const prompt = buildUserPrompt(responseIntentConstraint(intent), context, summary, turnHistory as any[] | null, message);
    stage = "user_message_persistence";
    const { error: userError } = await client.schema("bldr_club").from(
      "havok_messages",
    ).insert({ thread_id: threadId, role: "user", content: message || "📷" });
    if (userError) throw new Error("Não foi possível salvar a mensagem.");
    let usedAfter = quota.used + 1;
    if (!quota.unlimited && quotaAdmin) {
      const { data: total } = await quotaAdmin.schema("bldr_club").rpc("havok_usage_increment", {
        p_user_id: user.id,
        p_day: usageDate,
      });
      if (typeof total === "number") usedAfter = total;
    }
    // Garmin → BAE → HAVOK contextual: pergunta sobre dados Garmin (citada
    // explicitamente, ou de saúde sem WHOOP conectada) é respondida pelo BAE,
    // SEM chamar o modelo externo. Gravada como garmin_derived.
    let garminAnswered = false;
    let internalRaw: string | null = null;
    if (garminInternal === "allowed" && garminQuestion) {
      stage = "garmin_internal_answer";
      try {
        const whoop = garminQuestion.explicit ? null : await client.schema("bldr_club").from("whoop_tokens")
          .select("user_id").eq("user_id", user.id).maybeSingle();
        if (whoop && whoop.error) throw new Error("whoop_read");
        if (garminQuestion.explicit || !whoop?.data) {
          const end = new Date();
          const range = { start: new Date(end.getTime() - garminQuestion.periodDays * 86400000), end };
          const readPages = async () => {
            const read = workoutPageReader(client, user.id, range.start, range.end);
            const dates: string[] = [];
            let cursor: string | null = null;
            for (let i = 0; i < 5; i++) {
              const page = await read(cursor, 100);
              for (const s of page.sessions) if (s.completedAt) dates.push(s.completedAt.toISOString().slice(0, 10));
              if (!page.hasMore) break;
              cursor = page.nextCursor;
            }
            return dates;
          };
          const needsTraining = garminQuestion.topics.includes("stress_vs_training");
          const [days, acts, trainingDates] = await Promise.all([
            garminInternalReads.days(range), garminInternalReads.activities(range), needsTraining ? readPages() : Promise.resolve([]),
          ]);
          // deno-lint-ignore no-explicit-any
          const today = ((legacyContext as any)?.contextGuide?.today ?? null);
          const answer = composeGarminAnswer({ question: garminQuestion, range, days, activities: acts, trainingDates, today });
          internalRaw = JSON.stringify({
            version: 2, intent, message: answer.message, insights: [], artifact: null, actions: [],
            followUpSuggestions: answer.followUps, memoryCandidates: [],
          });
          garminAnswered = true;
        }
      } catch (_) {
        garminInternal = "read_failure"; // fail-closed: segue o fluxo normal sem Garmin
      }
    }
    // Pergunta que cita a Garmin e o gate não liberou: estado específico
    // (desconectada, sem consentimento, revogado, falha, rollout), sem modelo
    // — nunca a frase genérica "indisponível nesta fase".
    if (!garminAnswered && garminQuestion?.explicit && garminInternal !== "allowed") {
      const status = composeGarminStatus(garminInternal);
      if (status) {
        internalRaw = JSON.stringify({
          version: 2, intent, message: status, insights: [], artifact: null, actions: [],
          followUpSuggestions: [], memoryCandidates: [],
        });
        garminAnswered = true;
      }
    }
    stage = garminAnswered ? "garmin_internal_answer" : "anthropic_request";
    const rawResponse = internalRaw ?? await askClaude(
      prompt,
      typeof body.locale === "string" ? body.locale : "pt",
      // QA 01: política de contexto/capacidades em todo turno (+ V3).
      systemExtras(extraSystem) + (garminInternal === "allowed" ? "\n" + GARMIN_INTERNAL_MODEL_NOTE : "") +
        " " + ARTIFACTS_V2_PROMPT,
      image,
    );
    stage = "v2_response_validation";
    // F2: parsing tolerante + correções seguras de campos acessórios; a
    // validação V2 é a mesma. Falha → 422 estruturado e LOGADO (antes era
    // silencioso), sem conteúdo da mensagem/resposta.
    const normalized = normalizeOptionalResponseFields(parseModelJson(rawResponse));
    const repaired = repairResponseV2(normalized.response, intent);
    let response = validateResponseV2(repaired.response, intent);
    if (!response && (repaired.response as any)?.artifact != null) {
      response = validateResponseV2({ ...(repaired.response as any), artifact: null }, intent);
      if (response) repaired.repairs.push("artifact_dropped");
    }
    if (repaired.repairs.length || normalized.memoryCandidatesDropped) {
      console.log("havok response_repaired", JSON.stringify({
        requestId, repairs: repaired.repairs, memoryCandidatesDropped: normalized.memoryCandidatesDropped,
      }));
    }
    if (!response) {
      console.error("havok invalid_model_response", JSON.stringify({
        requestId, intent, field: v2FailureField(repaired.response, intent),
      }));
      return new Response(
        errorBody("invalid_model_response", "Resposta HAVOK inválida.", requestId, stage),
        {
          status: 422,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }
    stage = "artifact_resolution";
    // HAVOK v2: exercício sem match no catálogo não gera mais 422; segue com
    // name_localized/search_en e o app resolve na ExerciseDB ou usa free_name.
    let artifact = (await resolveWorkout(client, response.artifact)) ?? null;
    if (artifact?.type === "recipe") {
      const recipe = normalizeRecipe(artifact.data);
      artifact = recipe ? { type: "recipe", data: recipe as unknown as Record<string, unknown> } : null;
    }
    stage = "action_resolution";
    const actions = await resolveWorkoutActions(
      client,
      artifact,
      response.actions,
    );
    if (!actions) {
      return new Response(
        JSON.stringify({ error: "Não consegui validar a substituição de exercício." }),
        {
          status: 422,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }
    const safe = { ...response, artifact, actions };
    stage = "memory_persistence";
    // Garmin Rev 2.5 (FRM-0952 §15.11 c/e): turno com dados Garmin não cria
    // memória persistente — nada derivado de Garmin sobrevive à revogação.
    // BL-43: o servidor valida cada proposta contra a mensagem ATUAL do
    // usuário e confirma cada escrita; kill switch HAVOK_MEMORY_FORMATION.
    // F2: falha na memória nunca derruba a resposta conversacional.
    let memoryFilter: ReturnType<typeof filterMemoryProposals> = { accepted: [], rejected: [] };
    try {
      memoryFilter = filterMemoryProposals(
      garminUsed || garminAnswered || !memoryFormationEnabled((k) => Deno.env.get(k))
        ? []
        : safe.memoryCandidates as MemoryProposal[],
      message,
      ((legacyContext as any)?.contextGuide?.now?.localDate as string) ??
        new Date().toISOString().slice(0, 10),
      );
    } catch (_) {
      console.error("havok memory_filter_failed", JSON.stringify({ requestId }));
    }
    const memoryOutcome = await persistMemories(
      client,
      user.id,
      memoryFilter.accepted,
      memoryFilter.rejected.length,
    );
    // Só contagens e motivos: nada do conteúdo da memória.
    if (safe.memoryCandidates.length) {
      console.log("havok memory", JSON.stringify({
        requestId,
        ...memoryOutcome,
        reasons: memoryFilter.rejected.map((r) => r.reason),
      }));
    }
    stage = "garmin_internal_compose";
    // deno-lint-ignore no-explicit-any
    let garminInsight: any = null;
    if (garminInternal === "allowed" && !garminAnswered) {
      try {
        const end = new Date();
        const range = { start: new Date(end.getTime() - 7 * 86400000), end };
        const [days, acts] = await Promise.all([garminInternalReads.days(range), garminInternalReads.activities(range)]);
        garminInsight = composeGarminInsight(range, days, acts);
      } catch (_) {
        garminInternal = "read_failure";
      }
    }
    // Telemetria sem dados: só motivo e se houve resumo.
    console.log("havok garmin_internal", JSON.stringify({ requestId, reason: garminInternal, attached: garminInsight != null, answered: garminAnswered }));
    stage = "assistant_message_persistence";
    const { data: saved, error } = await client.schema("bldr_club").from(
      "havok_messages",
    ).insert({
      thread_id: threadId,
      role: "assistant",
      content: safe.message,
      artifact_type: safe.artifact?.type ?? null,
      artifact_data: safe.artifact?.data ?? null,
      response_version: 2,
      // garminInsight fica só em response_data (exibição); `content` — o que
      // volta ao modelo como histórico/resumo — é apenas o texto do modelo.
      response_data: { ...safe, memoryResult: memoryOutcome, ...(garminInsight ? { garminInsight } : {}) },
      // Resposta Garmin interna nunca volta ao modelo (historyForTurn/rowsForSummary).
      garmin_derived: garminUsed || garminAnswered,
    }).select().single();
    if (error) throw new Error("Não foi possível salvar a resposta.");
    stage = "thread_update";
    await client.schema("bldr_club").from("havok_threads").update({
      last_message_at: new Date().toISOString(),
    }).eq("id", threadId);
    stage = "thread_summary";
    await refreshThreadSummary(client, threadId, user.id);
    stage = "response";
    return new Response(JSON.stringify({
      ...saved,
      quota: { limit: quota.limit, used: quota.unlimited ? 0 : usedAfter, unlimited: quota.unlimited },
    }), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (error) {
    console.error("gerar-resposta-havok failed", {
      requestId,
      stage,
      message: (error as Error).message,
    });
    return new Response(
      errorBody("internal_error", "HAVOK indisponível no momento.", requestId, stage),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }
});
