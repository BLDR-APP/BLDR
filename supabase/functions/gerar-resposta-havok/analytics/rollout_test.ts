import { assertEquals } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import { analyticsV3EnabledFor, v3RolloutMode } from "./havok_v3.ts";

// ── Rollout V3 (OFF / INTERNAL / GLOBAL) ────────────────────────────────────
const U = "4f0c7c5e-1111-4222-8333-944455556666";
const env = (m: Record<string, string>) => (k: string) => m[k];
Deno.test("rollout: modos e falha segura", () => {
  assertEquals(v3RolloutMode(env({})), "OFF");
  assertEquals(v3RolloutMode(env({ HAVOK_ANALYTICS_V3_ROLLOUT_MODE: "GLOBAL" })), "OFF"); // kill switch vence
  assertEquals(v3RolloutMode(env({ HAVOK_ANALYTICS_V3: "true" })), "INTERNAL");
  assertEquals(v3RolloutMode(env({ HAVOK_ANALYTICS_V3: "true", HAVOK_ANALYTICS_V3_ROLLOUT_MODE: "global" })), "INTERNAL");
  assertEquals(v3RolloutMode(env({ HAVOK_ANALYTICS_V3: "true", HAVOK_ANALYTICS_V3_ROLLOUT_MODE: "OFF" })), "OFF");
  assertEquals(v3RolloutMode(env({ HAVOK_ANALYTICS_V3: "true", HAVOK_ANALYTICS_V3_ROLLOUT_MODE: "GLOBAL" })), "GLOBAL");
});
Deno.test("rollout: INTERNAL só allowlist (sem wildcard); GLOBAL todos autenticados", () => {
  const internal = { HAVOK_ANALYTICS_V3: "true", HAVOK_ANALYTICS_V3_ALLOWLIST: `*,${U}` };
  assertEquals(analyticsV3EnabledFor(env(internal), U), true);
  assertEquals(analyticsV3EnabledFor(env(internal), "5f0c7c5e-1111-4222-8333-944455556666"), false);
  assertEquals(analyticsV3EnabledFor(env({ HAVOK_ANALYTICS_V3: "true", HAVOK_ANALYTICS_V3_ALLOWLIST: "*" }), U), false);
  const global = { HAVOK_ANALYTICS_V3: "true", HAVOK_ANALYTICS_V3_ROLLOUT_MODE: "GLOBAL" };
  assertEquals(analyticsV3EnabledFor(env(global), U), true);
  assertEquals(analyticsV3EnabledFor(env(global), "not-a-uuid"), false);
  assertEquals(analyticsV3EnabledFor(env({ ...global, HAVOK_ANALYTICS_V3: "false" }), U), false);
});
