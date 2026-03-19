export type ManaToken =
  | { type: "color"; symbol: "W" | "U" | "B" | "R" | "G" | "C" }
  | { type: "generic"; value: string }
  | { type: "tap" }
  | { type: "phyrexian"; symbol: string };

const COLOR_SYMBOLS = new Set(["W", "U", "B", "R", "G", "C"]);

export function parseMana(manaCost: string | null): ManaToken[] {
  if (!manaCost) return [];
  const tokens: ManaToken[] = [];
  const matches = manaCost.matchAll(/\{([^}]+)\}/g);
  for (const match of matches) {
    const sym = match[1].toUpperCase();
    if (COLOR_SYMBOLS.has(sym)) {
      tokens.push({ type: "color", symbol: sym as "W" | "U" | "B" | "R" | "G" | "C" });
    } else if (sym === "T") {
      tokens.push({ type: "tap" });
    } else if (sym.includes("/")) {
      tokens.push({ type: "phyrexian", symbol: sym });
    } else {
      tokens.push({ type: "generic", value: sym });
    }
  }
  return tokens;
}

export const MANA_COLORS: Record<string, string> = {
  W: "bg-yellow-50 border border-yellow-300 text-yellow-800",
  U: "bg-blue-500 text-white",
  B: "bg-gray-800 text-white border border-gray-600",
  R: "bg-red-500 text-white",
  G: "bg-green-600 text-white",
  C: "bg-gray-400 text-white",
};
