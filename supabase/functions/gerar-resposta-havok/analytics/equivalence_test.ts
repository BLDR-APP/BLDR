// Equivalência com o BAE (Dart): mesmas fixtures e mesma paginação dos fakes
// de test/features/analytics/analytics_equivalence_test.dart.
import { assert, assertEquals } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import { executeTool } from "./tools.ts";
import { aggregate } from "./context.ts";
import { TOOL_IDS, type ToolStatus } from "./contracts.ts";
import { type CanonicalSession, mapSession, type WorkoutPage } from "./workout.ts";
import { type DailyPage, mapWhoopRow, unavailableProvider, whoopProvider } from "./health.ts";
import { mapMeasurement, type Measurement } from "./progress.ts";

const DIR = new URL("../../../../test/fixtures/analytics_equivalence/", import.meta.url);
// deno-lint-ignore no-explicit-any
const load = (n: string): any[] => JSON.parse(Deno.readTextFileSync(new URL(n, DIR)));

function deepEquals(actual: unknown, expected: unknown, path: string) {
  if (typeof expected === "number" && typeof actual === "number") {
    assert(Math.abs(actual - expected) < 1e-9, `${path}: ${actual} != ${expected}`);
  } else if (Array.isArray(expected)) {
    assert(Array.isArray(actual), path);
    assertEquals(actual.length, expected.length, `${path} length`);
    expected.forEach((e, i) => deepEquals(actual[i], e, `${path}[${i}]`));
  } else if (expected && typeof expected === "object") {
    assert(actual && typeof actual === "object", path);
    const a = actual as Record<string, unknown>, e = expected as Record<string, unknown>;
    assertEquals(new Set(Object.keys(a)), new Set(Object.keys(e)), `${path} keys`);
    for (const k of Object.keys(e)) deepEquals(a[k], e[k], `${path}.${k}`);
  } else {
    assertEquals(actual, expected, path);
  }
}

const ctx = { userId: "u1" };
const noop = { measurements: () => Promise.resolve([]), healthProviders: [] };

function workoutReader(sessions: CanonicalSession[]) {
  const t = (s: CanonicalSession) => (s.completedAt ?? s.startedAt)?.getTime() ?? null;
  const sorted = [...sessions].sort((a, b) => {
    const ta = t(a), tb = t(b);
    if (ta == null && tb == null) return a.id.localeCompare(b.id);
    if (ta == null) return 1;
    if (tb == null) return -1;
    return tb - ta || a.id.localeCompare(b.id);
  });
  return (cursor: string | null, limit: number): Promise<WorkoutPage> => {
    const offset = cursor ? Number(cursor.slice(1)) : 0;
    const page = sorted.slice(offset, offset + limit);
    const next = offset + page.length;
    const hasMore = next < sorted.length;
    return Promise.resolve({ sessions: page, hasMore, nextCursor: hasMore ? `p${next}` : null });
  };
}

for (const f of load("workout.json")) {
  Deno.test(`equivalência workout: ${f.name}`, async () => {
    // deno-lint-ignore no-explicit-any
    const sessions = f.sessions.map((s: any) => mapSession(s.source, s.session, s.sets, f.exercises));
    const r = await executeTool(TOOL_IDS.workout, {
      start: f.range.start, end: f.range.end, comparePreviousPeriod: f.comparePreviousPeriod,
      pageSize: f.pageSize, maxPages: f.maxPages,
    }, ctx, { ...noop, workoutPages: workoutReader(sessions) }, 0);
    assertEquals(r.status, f.expected.status);
    if (f.expected.metrics) deepEquals(r.metrics, f.expected.metrics, "metrics");
    if (f.expected.failure) deepEquals(r.failure, f.expected.failure, "failure");
  });
}

// deno-lint-ignore no-explicit-any
function whoopReader(rows: any[], connected: boolean, range: { start: string; end: string }) {
  const day = (d: Date) => d.toISOString().split("T")[0];
  return (before: Date | null, limit: number): Promise<DailyPage> => {
    if (!connected) return Promise.resolve({ availability: "disconnected", snapshots: [], nextBeforeDate: null });
    const filtered = rows.filter((r) =>
      r.date >= day(new Date(range.start)) && r.date < day(new Date(range.end)) && (!before || r.date < day(before))
    ).sort((a, b) => b.date.localeCompare(a.date));
    const hasMore = filtered.length > limit;
    const page = hasMore ? filtered.slice(0, limit) : filtered;
    return Promise.resolve({
      availability: page.length ? "data" : "empty", snapshots: page.map(mapWhoopRow),
      nextBeforeDate: hasMore ? new Date(page.at(-1).date) : null,
    });
  };
}

for (const f of load("health.json")) {
  Deno.test(`equivalência health: ${f.name}`, async () => {
    const r = await executeTool(TOOL_IDS.healthRecovery, {
      start: f.range.start, end: f.range.end, pageSize: f.pageSize, maxPages: f.maxPages,
    }, ctx, {
      ...noop, workoutPages: workoutReader([]),
      healthProviders: [whoopProvider(whoopReader(f.rows, f.connected, f.range)), unavailableProvider("appleHealth", "apple_health")],
    }, 0);
    assertEquals(r.status, f.expected.status);
    deepEquals(r.metrics.whoop, f.expected.whoop, "whoop");
  });
}

for (const f of load("progress.json")) {
  Deno.test(`equivalência progress: ${f.name}`, async () => {
    const rows = f.rows.map(mapMeasurement).filter((m: Measurement | null) => m != null);
    const r = await executeTool(TOOL_IDS.progress, { start: f.range.start, end: f.range.end, limit: f.limit }, ctx, {
      ...noop, workoutPages: workoutReader([]),
      measurements: (_range, limit) => Promise.resolve(rows.slice(0, limit)),
    }, 0);
    assertEquals(r.status, f.expected.status);
    assertEquals(r.metrics.completeness, f.expected.completeness);
    deepEquals(r.limitations, f.expected.limitations, "limitations");
    deepEquals(r.metrics.measurements, f.expected.measurements, "measurements");
  });
}

for (const f of load("context_aggregate.json")) {
  Deno.test(`equivalência agregado: ${f.statuses.join("+")}`, () => {
    assertEquals(aggregate(f.statuses as ToolStatus[]), f.expected);
  });
}

// Garmin Rev 2.5: mesmo motor determinístico do Dart (GarminAnalyticsEngine).
import { garminDaysFromRows, garminMetrics } from "./garmin.ts";
Deno.test("equivalência Garmin: fixtures compartilhadas", () => {
  for (const f of load("garmin.json")) {
    const days = garminDaysFromRows(f.rows.filter((r: { user_id: string }) => r.user_id === f.userId));
    const acts = f.activities.map((a: Record<string, unknown>) => a);
    const got = garminMetrics({ start: new Date(f.range.start), end: new Date(f.range.end) }, days, acts);
    deepEquals(got, f.expected, f.name);
  }
});
