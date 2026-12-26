// Espelho de ProgressAnalyticsEngine (+ mapeamento de user_measurements).
import { contains, type Period } from "./contracts.ts";

export interface Measurement { measurementType: string; value: number; unit: string; measuredAt: Date | null }

// deno-lint-ignore no-explicit-any
export function mapMeasurement(row: Record<string, any>): Measurement | null {
  // Divergência intencional e documentada: o repositório Dart converte value
  // nulo em 0; aqui a linha é descartada (nunca fabricar medida).
  if (typeof row.value !== "number") return null;
  const at = row.measured_at == null ? null : new Date(String(row.measured_at));
  return {
    measurementType: typeof row.measurement_type === "string" ? row.measurement_type : "",
    value: row.value,
    unit: typeof row.unit === "string" ? row.unit : "kg",
    measuredAt: at && !Number.isNaN(at.getTime()) ? at : null,
  };
}

export function summarizeProgress(range: Period, rows: Measurement[]) {
  const groups = new Map<string, Measurement[]>();
  for (const m of rows) {
    if (!m.measuredAt || !contains(range, m.measuredAt) || !m.measurementType) continue;
    groups.set(m.measurementType, [...(groups.get(m.measurementType) ?? []), m]);
  }
  const out: Record<string, unknown> = {};
  for (const [type, list] of groups) {
    list.sort((a, b) => a.measuredAt!.getTime() - b.measuredAt!.getTime());
    const first = list[0].value, latest = list[list.length - 1].value;
    out[type] = {
      unit: list[list.length - 1].unit,
      first, latest,
      absoluteChange: latest - first,
      percentChange: first === 0 ? null : (latest - first) / first * 100,
      points: list.map((m) => ({ at: m.measuredAt!.toISOString(), value: m.value })),
    };
  }
  return out;
}
