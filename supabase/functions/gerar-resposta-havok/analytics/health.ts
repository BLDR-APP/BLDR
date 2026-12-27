// Espelho de HealthRecoveryAnalyticsEngine + HealthRecoveryAnalyticsQuery,
// extensível por PROVEDOR. Nesta fase: WHOOP ativo; Apple Health e Garmin
// declarados como `unavailable` por política (não lidos).
import { contains, type Period, validation } from "./contracts.ts";

export type ProviderState = "data" | "empty" | "disconnected" | "failure" | "unavailable";

export interface DailySnapshot {
  sourceRecordId: string; date: Date;
  recoveryScore: number | null; hrvRmssd: number | null; restingHeartRateBpm: number | null;
  strainScore: number | null; sleepScore: number | null; sleepDurationMinutes: number | null;
}
export interface DailyPage { availability: "data" | "empty" | "disconnected"; snapshots: DailySnapshot[]; nextBeforeDate: Date | null }
export type DailyPageReader = (beforeDate: Date | null, limit: number) => Promise<DailyPage>;

export interface ProviderResult { state: ProviderState; metrics: Record<string, unknown>; failure?: string; history?: Record<string, unknown> }

/// Um provedor de saúde. Adicionar Garmin = registrar um novo provider aqui,
/// sem mudar o agregador (ver ADR).
export interface HealthProvider {
  id: string; // "whoop" | "appleHealth" | "garmin" ...
  source: string;
  read(range: Period, pageSize: number, maxPages: number): Promise<ProviderResult>;
}

// deno-lint-ignore no-explicit-any
export function mapWhoopRow(row: Record<string, any>): DailySnapshot {
  const n = (v: unknown) => typeof v === "number" ? v : null;
  return {
    sourceRecordId: String(row.id), date: new Date(String(row.date)),
    recoveryScore: n(row.recovery_score), hrvRmssd: n(row.hrv_rmssd), restingHeartRateBpm: n(row.resting_hr),
    strainScore: n(row.strain_score), sleepScore: n(row.sleep_score), sleepDurationMinutes: n(row.sleep_duration),
  };
}

const WHOOP_SERIES: [string, string, (s: DailySnapshot) => number | null][] = [
  ["recovery_score", "score", (s) => s.recoveryScore],
  ["hrv_rmssd", "ms", (s) => s.hrvRmssd],
  ["resting_heart_rate", "bpm", (s) => s.restingHeartRateBpm],
  ["strain", "score", (s) => s.strainScore],
  ["sleep_score", "score", (s) => s.sleepScore],
  ["sleep_duration", "minutes", (s) => s.sleepDurationMinutes],
];

/// Paginação WHOOP idêntica à Query Dart (dedupe por sourceRecordId, cursor
/// repetido e limite de páginas como falha).
export async function readWhoop(reader: DailyPageReader, pageSize: number, maxPages: number) {
  const all: DailySnapshot[] = [];
  const ids = new Set<string>();
  let cursor: Date | null = null;
  let availability: DailyPage["availability"] = "empty";
  for (let i = 0; i < maxPages; i++) {
    const page = await reader(cursor, pageSize);
    availability = page.availability;
    for (const s of page.snapshots) if (!ids.has(s.sourceRecordId)) { ids.add(s.sourceRecordId); all.push(s); }
    if (page.nextBeforeDate == null) return { availability, snapshots: all };
    if (cursor && cursor.getTime() === page.nextBeforeDate.getTime()) throw validation("Cursor WHOOP repetido.");
    cursor = page.nextBeforeDate;
  }
  throw validation("Limite de páginas WHOOP excedido.");
}

export function whoopMetrics(range: Period, snapshots: DailySnapshot[]) {
  const inRange = snapshots.filter((s) => contains(range, s.date));
  const metrics: Record<string, unknown> = {};
  for (const [key, unit, pick] of WHOOP_SERIES) {
    metrics[key] = { unit, values: inRange.map(pick).filter((v): v is number => v != null) };
  }
  return { days: inRange.length, metrics };
}

export function whoopProvider(reader: DailyPageReader): HealthProvider {
  return {
    id: "whoop", source: "whoop_daily_data",
    async read(range, pageSize, maxPages) {
      try {
        const r = await readWhoop(reader, pageSize, maxPages);
        const m = whoopMetrics(range, r.snapshots);
        const state: ProviderState = r.availability === "disconnected" ? "disconnected"
          : r.snapshots.length === 0 ? "empty" : "data";
        return { state, metrics: { days: m.days, metrics: m.metrics }, history: whoopHistory(range, r.snapshots) };
      } catch (e) {
        return { state: "failure", metrics: { days: null, metrics: {} }, failure: e instanceof Error ? e.message : "erro" };
      }
    },
  };
}

/// Provedor desligado por política (Apple Health nesta fase; Garmin até o contrato).
export const unavailableProvider = (id: string, source: string): HealthProvider => ({
  id, source, read: () => Promise.resolve({ state: "unavailable", metrics: {} }),
});

/// Agregação: mesma semântica da Query Dart entre provedores ATIVOS
/// (unavailable por política não conta como falha nem como dado).
export function aggregateHealth(results: Record<string, ProviderResult>) {
  const active = Object.values(results).filter((r) => r.state !== "unavailable");
  if (active.length === 0) return "unavailable" as const;
  const failures = active.filter((r) => r.state === "failure").length;
  if (failures === active.length) return "failure" as const;
  if (failures > 0 || active.some((r) => r.state === "disconnected")) return "partial" as const;
  return active.some((r) => r.state === "data") ? "success" as const : "empty" as const;
}

/// Datas e cobertura WHOOP (fora de `metrics`, que segue equivalente ao Dart).
/// Cada dia traz a DATA junto dos scores: nunca confundir score com dia do mês.
export function whoopHistory(range: Period, snapshots: DailySnapshot[]) {
  const day = (d: Date) => d.toISOString().slice(0, 10);
  const inRange = snapshots.filter((s) => contains(range, s.date)).sort((a, b) => a.date.getTime() - b.date.getTime());
  const requestedDays = Math.round((range.end.getTime() - range.start.getTime()) / 86400000);
  return {
    coverage: {
      requestedDays, daysWithData: inRange.length,
      firstDate: inRange.length ? day(inRange[0].date) : null,
      lastDate: inRange.length ? day(inRange[inRange.length - 1].date) : null,
      // Lacuna: menos dias com dado do que o período pedido (sincronização).
      gap: inRange.length < requestedDays,
    },
    daily: inRange.slice(-31).map((s) => ({
      date: day(s.date), recoveryPercent: s.recoveryScore, sleepScorePercent: s.sleepScore,
      sleepMinutes: s.sleepDurationMinutes, hrvMs: s.hrvRmssd, restingHrBpm: s.restingHeartRateBpm, strain: s.strainScore,
    })),
  };
}
