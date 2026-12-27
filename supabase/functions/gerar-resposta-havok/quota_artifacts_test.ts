import { assert, assertEquals } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import { decideQuota, localDayStartUtc, rowGrantsAccess, sanitizeOffset } from "./quota.ts";
import { exerciseNames, normalizeRecipe, validateImage } from "./artifacts_v2.ts";

const now = new Date("2026-12-27T15:00:00Z");
const deps = (o: Partial<Parameters<typeof decideQuota>[0]>) => ({
  subscriptions: async () => [],
  countSince: async () => 0,
  revenueCat: async () => "inactive" as const,
  now: () => now,
  ...o,
});

Deno.test("free: 0,1,2 liberam; 3 bloqueia", async () => {
  for (const used of [0, 1, 2]) {
    assert((await decideQuota(deps({ countSince: async () => used }), -180)).allowed);
  }
  const d = await decideQuota(deps({ countSince: async () => 3 }), -180);
  assertEquals([d.allowed, d.reason], [false, "limit_reached"]);
});

Deno.test("CLUB pelo banco (Stripe/espelho RC) é ilimitado", async () => {
  const d = await decideQuota(deps({
    subscriptions: async () => [{ status: "active", current_period_end: "2027-01-10T00:00:00Z" }],
    countSince: async () => 99,
  }), -180);
  assertEquals([d.allowed, d.unlimited, d.reason], [true, true, "club_db"]);
});

Deno.test("CLUB só no RevenueCat libera no limite", async () => {
  const d = await decideQuota(deps({ countSince: async () => 3, revenueCat: async () => "active" }), -180);
  assertEquals([d.allowed, d.reason], [true, "club_revenuecat"]);
});

Deno.test("falhas nunca bloqueiam", async () => {
  const rc = await decideQuota(deps({ countSince: async () => 5, revenueCat: async () => "unavailable" }), -180);
  assert(rc.allowed);
  const cnt = await decideQuota(deps({ countSince: () => Promise.reject(new Error("x")) }), -180);
  assert(cnt.allowed);
});

Deno.test("assinatura expirada ou cancelada não dá acesso", () => {
  assert(!rowGrantsAccess({ status: "active", current_period_end: "2026-12-01T00:00:00Z" }, now));
  assert(!rowGrantsAccess({ status: "canceled", current_period_end: "2027-12-01T00:00:00Z" }, now));
  assert(rowGrantsAccess({ status: "trialing", trial_end: "2027-01-01T00:00:00Z" }, now));
});

Deno.test("dia local (Brasília) começa às 03:00 UTC", () => {
  assertEquals(localDayStartUtc(new Date("2026-12-27T02:00:00Z"), -180).toISOString(), "2026-12-26T03:00:00.000Z");
  assertEquals(sanitizeOffset("abc"), -180);
  assertEquals(sanitizeOffset(60), 60);
});

Deno.test("receita normalizada; inválida é descartada", () => {
  const r = normalizeRecipe({
    title: "Bowl", mealSlot: "post_workout", kcal: "520", protein: 42, carbs: 55, fat: 12,
    ingredients: ["Arroz", { name: "Frango", grams: 150 }],
  });
  assertEquals(r?.mealSlot, "post_workout");
  assertEquals(r?.kcal, 520);
  assertEquals(r?.ingredients.length, 2);
  assertEquals(normalizeRecipe({ title: "x", kcal: -1, protein: 1, carbs: 1, fat: 1 }), null);
  assertEquals(normalizeRecipe({ title: "x", mealSlot: "brunch", kcal: 1, protein: 1, carbs: 1, fat: 1 })?.mealSlot, null);
});

Deno.test("nomes de exercício e imagem", () => {
  assertEquals(exerciseNames({ name_localized: "Supino reto", search_en: "barbell bench press" }),
    { nameLocalized: "Supino reto", searchEn: "barbell bench press" });
  assertEquals(exerciseNames({ nome: "Remada" }).searchEn, null);
  assertEquals(validateImage(undefined), undefined);
  assertEquals(validateImage({ mediaType: "image/gif", base64: "AAAA" }), null);
  assertEquals(validateImage({ mediaType: "image/jpeg", base64: "AAAA" })?.mediaType, "image/jpeg");
});
