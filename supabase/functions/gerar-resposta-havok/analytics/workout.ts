// Espelho de WorkoutAnalyticsEngine + WorkoutAnalyticsQuery (_ValidatingWorkoutReader)
// + regras de CanonicalWorkoutMapper usadas pelo cálculo.
import { contains, inDays, type Period, validation } from "./contracts.ts";

export type WorkoutSource = "personal" | "bldrClub";

export interface CanonicalSet {
  reps: number | null; weightKg: number | null; isCompleted: boolean; isSkipped: boolean;
}
export interface CanonicalExercise {
  internalExerciseId: string | null; exerciseDbId: string | null; templateExerciseId: string | null;
  primaryMuscleGroup: string | null; sets: CanonicalSet[];
  /// Nome do exercício (preenchido pelo leitor; opcional, fora da equivalência).
  name?: string | null;
  /// Exercício personalizado (`free_name` do registro), quando houver.
  freeName?: string | null;
}
export interface CanonicalSession {
  id: string; // "<source>:<sourceId>" (canonicalWorkoutSessionId)
  source: WorkoutSource;
  startedAt: Date | null; completedAt: Date | null; isCompleted: boolean;
  durationSeconds: number | null; exercises: CanonicalExercise[];
  /// Nome da sessão (leitor; opcional, fora da equivalência).
  name?: string | null;
}

// ── Mapper (CanonicalWorkoutMapper) ─────────────────────────────────────────
// deno-lint-ignore no-explicit-any
type Row = Record<string, any>;
const str = (v: unknown) => v == null ? null : String(v);
const int = (v: unknown) => typeof v === "number" ? Math.trunc(v) : null;
const dbl = (v: unknown) => typeof v === "number" ? v : null;
const date = (v: unknown) => {
  if (v == null) return null;
  const d = new Date(String(v));
  if (Number.isNaN(d.getTime())) throw validation("Invalid timestamp.");
  return d;
};
const cmpNullable = (a: number | null, b: number | null) =>
  a == null && b == null ? 0 : a == null ? 1 : b == null ? -1 : a - b;

export function mapSession(
  source: WorkoutSource, session: Row, sets: Row[], exercisesById: Record<string, Row>,
): CanonicalSession {
  const id = str(session.id);
  if (!id) throw validation("Missing required field: id.");
  const stored = session.is_completed;
  const groups = new Map<string, Row[]>();
  for (const s of sets) {
    const key = [int(s.order_index)?.toString() ?? "", str(s.exercise_id) ?? "", str(s.exercise_db_id) ?? "",
      str(s.workout_template_exercise_id) ?? "", str(s.free_name) ?? ""].join("|");
    groups.set(key, [...(groups.get(key) ?? []), s]);
  }
  const ordered = [...groups.values()].sort((l, r) =>
    cmpNullable(int(l[0].order_index), int(r[0].order_index)) ||
    cmpNullable(int(l[0].set_number), int(r[0].set_number)) ||
    String(l[0].id).localeCompare(String(r[0].id))
  );
  return {
    id: `${source}:${id}`,
    source,
    startedAt: date(session.started_at),
    completedAt: date(session.completed_at),
    isCompleted: typeof stored === "boolean" ? stored : date(session.completed_at) != null,
    durationSeconds: int(session.total_duration_seconds),
    exercises: ordered.map((g) => {
      const first = g[0];
      const internal = str(first.exercise_id);
      const ex = internal ? exercisesById[internal] : undefined;
      return {
        internalExerciseId: internal,
        exerciseDbId: str(first.exercise_db_id) ?? str(ex?.exercise_db_id),
        templateExerciseId: str(first.workout_template_exercise_id),
        primaryMuscleGroup: str(ex?.primary_muscle_group),
        freeName: str(first.free_name)?.trim() || null,
        sets: g.map((s) => {
          const skipped = s.is_skipped === true;
          const completedAt = date(s.completed_at);
          if (skipped && (completedAt != null || s.is_completed === true)) {
            throw validation("Skipped set cannot be completed.");
          }
          return {
            reps: int(s.reps), weightKg: dbl(s.weight_kg), isSkipped: skipped,
            isCompleted: !skipped && (typeof s.is_completed === "boolean" ? s.is_completed : completedAt != null),
          };
        }),
      };
    }),
  };
}

// ── Leitura paginada (contrato do CanonicalWorkoutReader) ───────────────────
export interface WorkoutPage { sessions: CanonicalSession[]; nextCursor: string | null; hasMore: boolean }
export type WorkoutPageReader = (cursor: string | null, limit: number) => Promise<WorkoutPage>;

/// _ValidatingWorkoutReader + WorkoutAnalyticsEngine._readUntil.
export async function readUntil(
  reader: WorkoutPageReader, start: Date, pageSize: number, maxPages: number,
): Promise<CanonicalSession[]> {
  const seen = new Set<string>();
  const issued = new Set<string>();
  const all: CanonicalSession[] = [];
  let cursor: string | null = null;
  for (let i = 0; i < maxPages; i++) {
    const page = await reader(cursor, pageSize);
    if (page.hasMore && page.nextCursor == null) throw validation("Página de histórico de treinos sem cursor.");
    if (page.nextCursor != null) {
      if (issued.has(page.nextCursor)) throw validation("Cursor do histórico de treinos repetido.");
      issued.add(page.nextCursor);
    }
    const fresh = page.sessions.filter((s) => !seen.has(s.id) && (seen.add(s.id), true));
    all.push(...fresh);
    const last = fresh.at(-1);
    const oldest = last ? (last.completedAt ?? last.startedAt) : null;
    if (!page.hasMore || (oldest != null && oldest.getTime() < start.getTime())) return all;
    cursor = page.nextCursor;
    if (cursor == null) return all;
  }
  throw validation("O intervalo excede o limite de páginas permitido para analytics.");
}

// ── Engine ──────────────────────────────────────────────────────────────────
const setVolume = (s: CanonicalSet) =>
  s.reps == null || s.weightKg == null || s.reps < 0 || s.weightKg < 0 ? null : s.reps * s.weightKg;
const utcDay = (d: Date) => Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate());
const inRange = (s: CanonicalSession, p: Period) => s.isCompleted && s.completedAt != null && contains(p, s.completedAt);

function volumeOf(sessions: CanonicalSession[]): number | null {
  let had = false, total = 0;
  for (const s of sessions.filter((x) => x.isCompleted)) {
    for (const e of s.exercises) for (const set of e.sets) {
      if (!set.isCompleted || set.isSkipped) continue;
      const v = setVolume(set);
      if (v == null) continue;
      had = true; total += v;
    }
  }
  return had ? total : null;
}

export interface WorkoutSummary {
  completedSessions: number; activeDays: number; weeklyFrequency: number; consistencyPercent: number;
  totalVolumeKg: number; averageDurationSeconds: number | null;
  volumeByMuscleGroup: Record<string, number>; completedSetsByExercise: Record<string, number>;
  previousPeriodVolumeKg: number | null; volumeDeltaPercent: number | null;
}

export function summarizeWorkouts(range: Period, all: CanonicalSession[], comparePrevious: boolean): WorkoutSummary {
  const dur = range.end.getTime() - range.start.getTime();
  const prevRange = { start: new Date(range.start.getTime() - (comparePrevious ? dur : 0)), end: range.start };
  const current = all.filter((s) => inRange(s, range));
  const previous = comparePrevious ? all.filter((s) => inRange(s, prevRange)) : [];
  const completed = current.filter((s) => s.isCompleted)
    .sort((a, b) => a.completedAt!.getTime() - b.completedAt!.getTime());
  const byMuscle: Record<string, number> = {};
  const byExercise: Record<string, number> = {};
  let volume = 0, durTotal = 0, durCount = 0;
  for (const s of completed) {
    if (s.durationSeconds != null && s.durationSeconds > 0) { durTotal += s.durationSeconds; durCount++; }
    for (const e of s.exercises) {
      const exId = e.internalExerciseId ?? e.exerciseDbId ?? e.templateExerciseId;
      for (const set of e.sets) {
        if (!set.isCompleted || set.isSkipped) continue;
        const v = setVolume(set);
        if (v == null) continue;
        volume += v;
        if (e.primaryMuscleGroup) byMuscle[e.primaryMuscleGroup] = (byMuscle[e.primaryMuscleGroup] ?? 0) + v;
        if (exId != null) byExercise[exId] = (byExercise[exId] ?? 0) + 1;
      }
    }
  }
  const days = new Set(completed.map((s) => utcDay(s.completedAt!)));
  const dayCount = inDays(range.start, range.end);
  const prevVolume = volumeOf(previous);
  return {
    completedSessions: completed.length,
    activeDays: days.size,
    weeklyFrequency: dayCount === 0 ? 0 : completed.length / dayCount * 7,
    consistencyPercent: dayCount === 0 ? 0 : days.size / dayCount * 100,
    totalVolumeKg: volume,
    averageDurationSeconds: durCount === 0 ? null : durTotal / durCount,
    volumeByMuscleGroup: byMuscle,
    completedSetsByExercise: byExercise,
    previousPeriodVolumeKg: previous.length === 0 ? null : prevVolume,
    volumeDeltaPercent: prevVolume == null || prevVolume === 0 ? null : (volume - prevVolume) / prevVolume * 100,
  };
}

// ── Histórico consolidado (smoke test BAE, 2026-12-26) ─────────────────────
// Fatos ADICIONAIS ao WorkoutSummary (que segue idêntico ao Dart): origem de
// cada sessão (FREE = personal, CLUB = bldrClub, mesmo app), última sessão,
// datas e progressão de carga por exercício. Dedupe pelo id canônico.
export const SOURCE_LABEL: Record<WorkoutSource, "FREE" | "CLUB"> = { personal: "FREE", bldrClub: "CLUB" };
const isoDay = (d: Date) => d.toISOString().slice(0, 10);

export function lastSessionFact(s: CanonicalSession) {
  const sets = s.exercises.flatMap((e) => e.sets).filter((x) => x.isCompleted && !x.isSkipped);
  return {
    date: isoDay(s.completedAt!), source: SOURCE_LABEL[s.source], name: s.name ?? null,
    durationMinutes: s.durationSeconds == null ? null : Math.round(s.durationSeconds / 60),
    exercises: s.exercises.length, completedSets: sets.length,
  };
}

export function workoutHistory(range: Period, all: CanonicalSession[]) {
  const seen = new Set<string>();
  const done = all.filter((s) => inRange(s, range) && !seen.has(s.id) && seen.add(s.id))
    .sort((a, b) => a.completedAt!.getTime() - b.completedAt!.getTime());
  const bySource: Record<string, { sessions: number; volumeKg: number; lastDate: string | null }> = {
    FREE: { sessions: 0, volumeKg: 0, lastDate: null }, CLUB: { sessions: 0, volumeKg: 0, lastDate: null },
  };
  const prog = new Map<string, { exercise: string; muscleGroup: string | null; points: { date: string; maxKg: number }[] }>();
  let excludedUnidentified = 0;
  for (const s of done) {
    const b = bySource[SOURCE_LABEL[s.source]];
    b.sessions++; b.volumeKg += volumeOf([s]) ?? 0; b.lastDate = isoDay(s.completedAt!);
    for (const e of s.exercises) {
      const w = e.sets.filter((x) => x.isCompleted && !x.isSkipped && x.weightKg != null && x.weightKg > 0).map((x) => x.weightKg!);
      if (!w.length) continue;
      const id = exerciseIdentity(e);
      if (!id) { excludedUnidentified++; continue; } // sem identidade confiável: fora da progressão
      const key = id.key;
      const p = prog.get(key) ?? { exercise: id.name, muscleGroup: e.primaryMuscleGroup, points: [] };
      p.points.push({ date: isoDay(s.completedAt!), maxKg: Math.max(...w) });
      prog.set(key, p);
    }
  }
  for (const b of Object.values(bySource)) b.volumeKg = Math.round(b.volumeKg);
  const progression = [...prog.values()].filter((p) => p.points.length >= 2)
    .sort((a, b) => b.points.length - a.points.length).slice(0, 8)
    .map((p) => ({
      exercise: p.exercise, muscleGroup: p.muscleGroup, sessions: p.points.length,
      first: p.points[0], last: p.points[p.points.length - 1],
      bestKg: Math.max(...p.points.map((x) => x.maxKg)),
    }));
  return {
    period: { start: isoDay(range.start), end: isoDay(range.end), days: Math.round((range.end.getTime() - range.start.getTime()) / 86400000) },
    sessionsBySource: bySource,
    lastCompletedSession: done.length ? lastSessionFact(done[done.length - 1]) : null,
    sessionDates: done.slice(-60).map((s) => ({ date: isoDay(s.completedAt!), source: SOURCE_LABEL[s.source] })),
    progression,
    // Ocorrências (exercício × sessão) com carga mas sem identidade/nome
    // confiável: não entram na progressão individual.
    progressionExcludedUnidentified: excludedUnidentified,
    loadCriterion: "maior carga (kg) entre as séries concluídas de cada sessão",
  };
}

const GENERIC_NAME = /^(exercicio|exercise|sem nome|unnamed|unknown|desconhecido|outro|custom|personalizado|teste|test|x+|-+|\.+|\d+)$/;
const foldName = (s: string) => s.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/\s+/g, " ").trim();

/// Identidade canônica para progressão: id interno ou da biblioteca COM nome
/// resolvido; exercício personalizado pelo nome digitado. Nome ausente ou
/// genérico → null (nunca agrupar exercícios distintos sob "sem nome").
export function exerciseIdentity(e: CanonicalExercise): { key: string; name: string } | null {
  const named = e.name?.trim();
  if (named && !GENERIC_NAME.test(foldName(named))) {
    if (e.internalExerciseId) return { key: `ex:${e.internalExerciseId}`, name: named };
    if (e.exerciseDbId) return { key: `db:${e.exerciseDbId}`, name: named };
  }
  const free = e.freeName?.trim();
  if (free && !GENERIC_NAME.test(foldName(free))) return { key: `custom:${foldName(free)}`, name: free };
  return null;
}
