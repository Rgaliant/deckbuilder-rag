import { parseMana, MANA_COLORS } from "../../utils/manaSymbols";

export function ManaCost({ cost }: { cost: string | null }) {
  if (!cost) return null;
  const tokens = parseMana(cost);

  return (
    <span className="inline-flex items-center gap-0.5 flex-wrap">
      {tokens.map((token, i) => {
        if (token.type === "color") {
          return (
            <span
              key={i}
              className={`inline-flex items-center justify-center w-4 h-4 rounded-full text-[10px] font-bold ${MANA_COLORS[token.symbol] ?? "bg-gray-500 text-white"}`}
            >
              {token.symbol}
            </span>
          );
        }
        if (token.type === "generic") {
          return (
            <span
              key={i}
              className="inline-flex items-center justify-center w-4 h-4 rounded-full text-[10px] font-bold bg-gray-600 text-white"
            >
              {token.value}
            </span>
          );
        }
        if (token.type === "tap") {
          return (
            <span key={i} className="inline-flex items-center justify-center w-4 h-4 rounded-full text-[10px] font-bold bg-amber-600 text-white">
              T
            </span>
          );
        }
        return (
          <span key={i} className="inline-flex items-center justify-center w-4 h-4 rounded-full text-[10px] font-bold bg-purple-600 text-white">
            {token.symbol}
          </span>
        );
      })}
    </span>
  );
}
