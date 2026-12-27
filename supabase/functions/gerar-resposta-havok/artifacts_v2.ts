// HAVOK v2 — contratos de artefato: receita/refeição (card interativo no
// chat, salva nas 6 refeições do app) e exercícios com nome no idioma do
// usuário + termo técnico em inglês para a ExerciseDB (resolvida no app).

/** Chaves gravadas em meal_type pela tela de Nutrição (NutritionMealSlot). */
export const MEAL_SLOTS = [
  "breakfast",
  "snack",
  "lunch",
  "pre_workout",
  "post_workout",
  "dinner",
] as const;
export type MealSlot = typeof MEAL_SLOTS[number];

export type RecipeIngredient = { name: string; grams: number | null };
export type RecipeData = {
  title: string;
  badge: string | null;
  mealSlot: MealSlot | null;
  kcal: number;
  protein: number;
  carbs: number;
  fat: number;
  ingredients: RecipeIngredient[];
  fromPhoto: boolean;
};

export const ARTIFACTS_V2_PROMPT =
  `Refeições: quando o usuário pedir refeição, receita, dieta, lanche ou enviar foto de comida/prato/rótulo, responda com artifact {"type":"recipe","data":{"title":"nome do prato","badge":"contexto curto (ex.: Pós-treino)","mealSlot":"breakfast|snack|lunch|pre_workout|post_workout|dinner","kcal":0,"protein":0,"carbs":0,"fat":0,"ingredients":[{"name":"ingrediente com preparo","grams":0}],"fromPhoto":false}}. Macros em gramas, kcal total da porção, números reais estimados (foto: estime pelo que se vê e diga na mensagem que é estimativa). Use a meta e o que falta no contexto quando existir. Foto que não é comida: responda normalmente, sem artifact de receita. ` +
  `Treinos: em artifact workout, cada exercício traz "name_localized" (nome natural no idioma da resposta), "search_en" (nome técnico em inglês, como na ExerciseDB, ex.: "barbell bench press"), "nome" igual a name_localized, "series" e "repeticoes".`;

function num(v: unknown, max: number): number | null {
  const n = typeof v === "number" ? v : typeof v === "string" ? Number(v) : NaN;
  if (!Number.isFinite(n) || n < 0 || n > max) return null;
  return Math.round(n * 10) / 10;
}

function text(v: unknown, max: number): string | null {
  if (typeof v !== "string") return null;
  const t = v.replace(/\s+/g, " ").trim();
  return t ? t.slice(0, max) : null;
}

/** Receita do modelo → dados seguros para o card, ou null (artifact
 * descartado; a mensagem de texto continua). Nunca gera 422. */
export function normalizeRecipe(raw: unknown): RecipeData | null {
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) return null;
  const d = raw as Record<string, unknown>;
  const title = text(d.title ?? d.nome ?? d.name, 120);
  const kcal = num(d.kcal ?? d.calories ?? d.calorias, 5000);
  const protein = num(d.protein ?? d.proteina, 500);
  const carbs = num(d.carbs ?? d.carboidratos, 800);
  const fat = num(d.fat ?? d.gordura, 400);
  if (!title || kcal == null || protein == null || carbs == null || fat == null) {
    return null;
  }
  if (kcal === 0 && protein === 0 && carbs === 0 && fat === 0) return null;
  const rawList = Array.isArray(d.ingredients ?? d.ingredientes)
    ? (d.ingredients ?? d.ingredientes) as unknown[]
    : [];
  const ingredients: RecipeIngredient[] = [];
  for (const item of rawList.slice(0, 15)) {
    if (typeof item === "string") {
      const name = text(item, 120);
      if (name) ingredients.push({ name, grams: null });
      continue;
    }
    const row = item && typeof item === "object" ? item as Record<string, unknown> : null;
    const name = text(row?.name ?? row?.nome, 120);
    if (name) ingredients.push({ name, grams: num(row?.grams ?? row?.gramas, 5000) });
  }
  const slot = typeof d.mealSlot === "string" && (MEAL_SLOTS as readonly string[]).includes(d.mealSlot)
    ? d.mealSlot as MealSlot
    : null;
  return {
    title,
    badge: text(d.badge, 40),
    mealSlot: slot,
    kcal,
    protein,
    carbs,
    fat,
    ingredients,
    fromPhoto: d.fromPhoto === true,
  };
}

/** Exercício do modelo com os dois nomes. name_localized cai para nome/name;
 * search_en fica null se ausente (o app tenta o nome localizado). */
export function exerciseNames(entry: Record<string, unknown>): {
  nameLocalized: string;
  searchEn: string | null;
} {
  const nameLocalized = text(entry.name_localized, 120) ??
    text(entry.nome, 120) ?? text(entry.name, 120) ?? "";
  return { nameLocalized, searchEn: text(entry.search_en, 120) };
}

// ── Imagem (câmera do composer / foto de refeição da Nutrição) ──────────────

const IMAGE_TYPES = new Set(["image/jpeg", "image/png", "image/webp"]);
/** ~1,5 MB binário em base64. O app comprime antes (≤ 1280 px, JPEG 70). */
export const MAX_IMAGE_BASE64 = 2_000_000;

export type ImageInput = { mediaType: string; data: string };

/** undefined = sem imagem; null = imagem inválida (400). */
export function validateImage(raw: unknown): ImageInput | null | undefined {
  if (raw == null) return undefined;
  if (typeof raw !== "object" || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  const mediaType = typeof r.mediaType === "string" ? r.mediaType : "";
  const data = typeof r.base64 === "string" ? r.base64.replace(/\s/g, "") : "";
  if (!IMAGE_TYPES.has(mediaType) || !data || data.length > MAX_IMAGE_BASE64) {
    return null;
  }
  if (!/^[A-Za-z0-9+/]+=*$/.test(data)) return null;
  return { mediaType, data };
}
