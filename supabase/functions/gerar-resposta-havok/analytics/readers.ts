// Leituras Supabase do servidor (12.3). Sempre com o cliente criado a partir
// do JWT do usuário (RLS) E filtro explícito pelo userId do auth.getUser —
// nunca por um identificador vindo do modelo ou do payload.
import { type Period, server } from "./contracts.ts";
import { type CanonicalSession, mapSession, type WorkoutPage, type WorkoutSource } from "./workout.ts";
import { mapMeasurement, type Measurement } from "./progress.ts";
import { type DailyPage, type HealthProvider, mapWhoopRow, unavailableProvider, whoopProvider } from "./health.ts";
import type { AnalyticsSources } from "./tools.ts";
import {
  type GarminActivity, type GarminDay, garminDaysFromRows, type GarminGateTrace, garminProvider,
  GARMIN_AI_PURPOSE, HAVOK_AI_PROVIDER,
} from "./garmin.ts";

// deno-lint-ignore no-explicit-any
type Client = any;

const SESSION_COLS = "id, user_id, workout_template_id, name, started_at, completed_at, total_duration_seconds, is_completed";
const PERSONAL_SETS = "id, user_workout_id, exercise_id, exercise_db_id, workout_template_exercise_id, set_number, order_index, reps, weight_kg, completed_at, is_skipped, free_name";
const CLUB_SETS = "id, user_workout_id, exercise_id, workout_template_exercise_id, set_number, order_index, reps, weight_kg, completed_at, is_skipped, free_name";
const TABLES: Record<WorkoutSource, { sessions: string; sets: string; cols: string }> = {
  personal: { sessions: "user_workouts", sets: "workout_exercise_sets", cols: PERSONAL_SETS },
  bldrClub: { sessions: "club_user_workouts", sets: "club_workout_exercise_sets", cols: CLUB_SETS },
};

/// Chave ordenável com precisão de microssegundos (o Postgres devolve
/// frações variáveis, ex.: "…09:00:00.1234+00:00"; Date só guarda ms).
export function sortableTs(raw: string): string {
  const m = /^(.*T\d{2}:\d{2}:\d{2})(?:\.(\d+))?(.*)$/.exec(raw);
  const base = m ? Date.parse(`${m[1]}${m[3] || "Z"}`) : NaN;
  if (Number.isNaN(base)) throw server("Data de conclusão inválida no histórico de treinos.");
  const micros = (m![2] ?? "").padEnd(6, "0").slice(0, 6);
  return `${String(base).padStart(15, "0")}${micros}`;
}

const SOURCES: WorkoutSource[] = ["bldrClub", "personal"]; // ordem de desempate = ordem alfabética
const SET_PAGE = 1000; // limite padrão de linhas do PostgREST
const ID_CHUNK = 100;

interface Cursor { ts: string; source: WorkoutSource; id: string }
const encodeCursor = (c: Cursor) => JSON.stringify([c.ts, c.source, c.id]);
function decodeCursor(raw: string): Cursor {
  try {
    const [ts, source, id] = JSON.parse(raw);
    if (typeof ts === "string" && SOURCES.includes(source) && typeof id === "string") return { ts, source, id };
  } catch (_) { /* cai no erro abaixo */ }
  throw server("Cursor do histórico de treinos inválido.");
}

/// Ordem total: completed_at desc (µs), depois source asc, depois id asc.
const compare = (a: Cursor, b: Cursor) => {
  const ta = sortableTs(a.ts), tb = sortableTs(b.ts);
  if (ta !== tb) return ta < tb ? 1 : -1;
  if (a.source !== b.source) return a.source < b.source ? -1 : 1;
  return a.id < b.id ? -1 : a.id > b.id ? 1 : 0;
};

// deno-lint-ignore no-explicit-any
async function allSets(client: Client, source: WorkoutSource, ids: string[]): Promise<any[]> {
  // deno-lint-ignore no-explicit-any
  const out: any[] = [];
  for (let c = 0; c < ids.length; c += ID_CHUNK) {
    const chunk = ids.slice(c, c + ID_CHUNK);
    for (let from = 0;; from += SET_PAGE) {
      const { data, error } = await client.from(TABLES[source].sets).select(TABLES[source].cols)
        .in("user_workout_id", chunk).order("id", { ascending: true }).range(from, from + SET_PAGE - 1);
      if (error) throw server("Não foi possível ler as séries.");
      out.push(...(data ?? []));
      if ((data ?? []).length < SET_PAGE) break;
    }
  }
  return out;
}

/// Keyset exato sobre FREE + CLUB. Cada tabela recebe só linhas
/// estritamente depois do cursor, então `hasMore` é fiel mesmo com
/// timestamps empatados.
export function workoutPageReader(client: Client, userId: string, from: Date, to: Date) {
  return async (rawCursor: string | null, limit: number): Promise<WorkoutPage> => {
    const cursor = rawCursor ? decodeCursor(rawCursor) : null;
    const pages = await Promise.all(SOURCES.map(async (source) => {
      let q = client.from(TABLES[source].sessions).select(SESSION_COLS).eq("user_id", userId)
        .not("completed_at", "is", null).gte("completed_at", from.toISOString()).lt("completed_at", to.toISOString());
      if (cursor) {
        if (source > cursor.source) q = q.lte("completed_at", cursor.ts);
        else if (source < cursor.source) q = q.lt("completed_at", cursor.ts);
        else q = q.or(`completed_at.lt.${cursor.ts},and(completed_at.eq.${cursor.ts},id.gt.${cursor.id})`);
      }
      const { data, error } = await q.order("completed_at", { ascending: false }).order("id", { ascending: true }).limit(limit + 1);
      if (error) throw server("Não foi possível ler o histórico de treinos.");
      // deno-lint-ignore no-explicit-any
      return (data ?? []).filter((r: any) => r.user_id === userId && typeof r.completed_at === "string")
        // deno-lint-ignore no-explicit-any
        .map((row: any) => ({ key: { ts: row.completed_at as string, source, id: String(row.id) }, row }));
    }));
    const all = pages.flat()
      .filter((x) => !cursor || compare(x.key, cursor) > 0)
      .sort((a, b) => compare(a.key, b.key));
    const page = all.slice(0, limit);
    const hasMore = all.length > limit;
    const sessions: CanonicalSession[] = [];
    for (const source of SOURCES) {
      const rows = page.filter((x) => x.key.source === source).map((x) => x.row);
      if (rows.length === 0) continue;
      // deno-lint-ignore no-explicit-any
      const sets = await allSets(client, source, rows.map((r: any) => String(r.id)));
      // deno-lint-ignore no-explicit-any
      const exIds = [...new Set(sets.map((s: any) => s.exercise_id).filter(Boolean))] as string[];
      // Registros antigos só com exercise_db_id: nome pela biblioteca do BLDR.
      // deno-lint-ignore no-explicit-any
      const dbIds = [...new Set(sets.filter((s: any) => !s.exercise_id && s.exercise_db_id).map((s: any) => String(s.exercise_db_id)))] as string[];
      const namesByDbId: Record<string, string> = {};
      for (let c = 0; c < dbIds.length; c += ID_CHUNK) {
        const { data: ex, error: exErr } = await client.from("exercises")
          .select("exercise_db_id, name").in("exercise_db_id", dbIds.slice(c, c + ID_CHUNK));
        if (exErr) throw server("Não foi possível ler os exercícios.");
        for (const e of (ex ?? []) as { exercise_db_id: string | null; name: string | null }[]) {
          if (e.exercise_db_id && e.name?.trim()) namesByDbId[String(e.exercise_db_id)] = e.name.trim();
        }
      }
      const exercises: Record<string, unknown> = {};
      for (let c = 0; c < exIds.length; c += ID_CHUNK) {
        const { data: ex, error: exErr } = await client.from("exercises")
          .select("id, exercise_db_id, primary_muscle_group, name").in("id", exIds.slice(c, c + ID_CHUNK));
        if (exErr) throw server("Não foi possível ler os exercícios.");
        // deno-lint-ignore no-explicit-any
        for (const e of ex ?? []) exercises[(e as any).id] = e;
      }
      for (const r of rows) {
        // deno-lint-ignore no-explicit-any
        const mapped = mapSession(source, r, sets.filter((s: any) => String(s.user_workout_id) === String(r.id)), exercises as any);
        mapped.name = typeof r.name === "string" ? r.name : null;
        for (const e of mapped.exercises) {
          // deno-lint-ignore no-explicit-any
          const ex = e.internalExerciseId ? (exercises as any)[e.internalExerciseId] : null;
          e.name = (typeof ex?.name === "string" && ex.name.trim() ? ex.name.trim() : null) ??
            (e.exerciseDbId ? namesByDbId[e.exerciseDbId] ?? null : null);
        }
        sessions.push(mapped);
      }
    }
    const order = new Map(page.map((x, i) => [`${x.key.source}:${x.key.id}`, i]));
    sessions.sort((a, b) => order.get(a.id)! - order.get(b.id)!);
    const last = page.at(-1);
    return { sessions, hasMore, nextCursor: hasMore && last ? encodeCursor(last.key) : null };
  };
}

export function measurementsReader(client: Client, userId: string) {
  return async (range: Period, limit: number): Promise<Measurement[]> => {
    const { data, error } = await client.from("user_measurements").select("measurement_type, value, unit, measured_at")
      .eq("user_id", userId).gte("measured_at", range.start.toISOString()).lte("measured_at", range.end.toISOString())
      .order("measured_at", { ascending: false }).limit(limit);
    if (error) throw server("Não foi possível ler as medições.");
    return (data ?? []).map(mapMeasurement).filter((m: Measurement | null): m is Measurement => m != null);
  };
}

function whoopDailyReader(client: Client, userId: string, range: Period) {
  const day = (d: Date) => d.toISOString().split("T")[0];
  return async (before: Date | null, limit: number): Promise<DailyPage> => {
    const { data: tok, error: tokErr } = await client.schema("bldr_club").from("whoop_tokens")
      .select("user_id").eq("user_id", userId).maybeSingle();
    if (tokErr) throw server("Não foi possível ler os dados WHOOP.");
    if (!tok) return { availability: "disconnected", snapshots: [], nextBeforeDate: null };
    let q = client.schema("bldr_club").from("whoop_daily_data")
      .select("id, user_id, date, recovery_score, hrv_rmssd, resting_hr, strain_score, sleep_score, sleep_duration, synced_at")
      .eq("user_id", userId).gte("date", day(range.start)).lt("date", day(range.end));
    if (before) q = q.lt("date", day(before));
    const { data, error } = await q.order("date", { ascending: false }).limit(limit + 1);
    if (error) throw server("Não foi possível ler os dados WHOOP.");
    const rows = data ?? [];
    const hasMore = rows.length > limit;
    const pageRows = hasMore ? rows.slice(0, limit) : rows;
    return {
      availability: pageRows.length ? "data" : "empty",
      snapshots: pageRows.map(mapWhoopRow),
      nextBeforeDate: hasMore ? new Date(String(pageRows.at(-1).date)) : null,
    };
  };
}

export interface GarminOptions { get: (k: string) => string | undefined; trace: GarminGateTrace }

const GARMIN_DAILY_LIMIT = 400;
const GARMIN_ACTIVITY_LIMIT = 200;

/// Leituras Garmin (RLS do usuário + filtro explícito). Só chamadas depois do
/// gate de ambiente; conexão/consentimento antes de qualquer métrica.
/// `statusClient`: `bldr_club.garmin_tokens` não é legível por
/// `authenticated` (guarda tokens). O status da conexão é lido com o cliente
/// de serviço, filtrado pelo usuário AUTENTICADO e só com status/permissões —
/// nunca tokens. Sem ele, a leitura falha → gate fail-closed.
export function garminReads(client: Client, userId: string, purpose: string = GARMIN_AI_PURPOSE, statusClient?: Client) {
  const day = (d: Date) => d.toISOString().split("T")[0];
  return {
    async connection() {
      const { data, error } = await (statusClient ?? client).schema("bldr_club").from("garmin_tokens")
        .select("status, permissions").eq("user_id", userId).maybeSingle();
      if (error) throw server("garmin_connection");
      return data ? { status: data.status ?? null, permissions: Array.isArray(data.permissions) ? data.permissions : [] } : null;
    },
    async consent() {
      const { data, error } = await client.from("wearable_ai_consents")
        .select("policy_version, revoked_at").eq("user_id", userId)
        .eq("provider", "garmin").eq("purpose", purpose).maybeSingle();
      if (error) throw server("garmin_consent");
      return data ?? null;
    },
    async days(range: Period): Promise<GarminDay[]> {
      const { data, error } = await client.from("garmin_health_summaries")
        .select("user_id, summary_type, calendar_date, metrics")
        .eq("user_id", userId).gte("calendar_date", day(range.start)).lt("calendar_date", day(range.end))
        .order("calendar_date", { ascending: true }).limit(GARMIN_DAILY_LIMIT);
      if (error) throw server("garmin_days");
      return garminDaysFromRows((data ?? []).filter((r: { user_id: string }) => r.user_id === userId));
    },
    async activities(range: Period): Promise<GarminActivity[]> {
      const { data, error } = await client.from("wearable_activities")
        .select("user_id, started_at, duration_seconds, distance_km, average_heart_rate, activity_type")
        .eq("user_id", userId).eq("provider", "garmin")
        .gte("started_at", range.start.toISOString()).lt("started_at", range.end.toISOString())
        .order("started_at", { ascending: true }).limit(GARMIN_ACTIVITY_LIMIT);
      if (error) throw server("garmin_activities");
      const num = (v: unknown) => v == null ? null : Number.isFinite(Number(v)) ? Number(v) : null;
      return (data ?? []).filter((r: { user_id: string }) => r.user_id === userId).map((r: Record<string, unknown>) => ({
        startedAt: String(r.started_at), durationSeconds: num(r.duration_seconds), distanceKm: num(r.distance_km),
        averageHeartRate: num(r.average_heart_rate), activityType: typeof r.activity_type === "string" ? r.activity_type : null,
      }));
    },
  };
}

/// Provedores de saúde. Garmin é um provider do mesmo registro, protegido pelo
/// AI Compliance Gate (fail-closed: sem opções → nunca lido).
export function healthProviders(client: Client, userId: string, range: Period, garmin?: GarminOptions): HealthProvider[] {
  return [
    whoopProvider(whoopDailyReader(client, userId, range)),
    unavailableProvider("appleHealth", "apple_health"),
    garmin
      ? garminProvider(garminReads(client, userId), {
        get: garmin.get, userId, purpose: GARMIN_AI_PURPOSE, aiProvider: HAVOK_AI_PROVIDER,
      }, garmin.trace)
      : unavailableProvider("garmin", "garmin"),
  ];
}

export function supabaseSources(client: Client, userId: string, range: Period, comparePrevious: boolean, garmin?: GarminOptions): AnalyticsSources {
  const dur = range.end.getTime() - range.start.getTime();
  const from = new Date(range.start.getTime() - (comparePrevious ? dur : 0));
  return {
    workoutPages: workoutPageReader(client, userId, from, range.end),
    measurements: measurementsReader(client, userId),
    healthProviders: healthProviders(client, userId, range, garmin),
    // Mais recente primeiro: 1 item basta (mesmo leitor, mesmo isolamento).
    latestSession: async () =>
      (await workoutPageReader(client, userId, new Date(range.end.getTime() - 366 * 86400000), range.end)(null, 1)).sessions[0] ?? null,
  };
}
