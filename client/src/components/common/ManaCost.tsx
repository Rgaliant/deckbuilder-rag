import { parseMana, MANA_COLORS } from "../../utils/manaSymbols";

interface ManaCostProps {
  cost: string | null;
  size?: "sm" | "md" | "lg";
}

const SIZE_CLASSES = {
  sm: "w-4 h-4 text-[10px]",
  md: "w-6 h-6 text-xs",
  lg: "w-8 h-8 text-sm",
};

export function ManaCost({ cost, size = "sm" }: ManaCostProps) {
  if (!cost) return null;
  const tokens = parseMana(cost);
  const cls = SIZE_CLASSES[size];

  return (
    <span className="inline-flex items-center gap-0.5 flex-wrap">
      {tokens.map((token, i) => {
        if (token.type === "color") {
          return (
            <span
              key={i}
              className={`inline-flex items-center justify-center rounded-full font-bold ${cls} ${MANA_COLORS[token.symbol] ?? "bg-gray-500 text-white"}`}
            >
              {token.symbol}
            </span>
          );
        }
        if (token.type === "generic") {
          return (
            <span
              key={i}
              className={`inline-flex items-center justify-center rounded-full font-bold bg-gray-600 text-white ${cls}`}
            >
              {token.value}
            </span>
          );
        }
        if (token.type === "tap") {
          return (
            <span key={i} className={`inline-flex items-center justify-center rounded-full font-bold bg-amber-600 text-white ${cls}`}>
              T
            </span>
          );
        }
        return (
          <span key={i} className={`inline-flex items-center justify-center rounded-full font-bold bg-purple-600 text-white ${cls}`}>
            {token.symbol}
          </span>
        );
      })}
    </span>
  );
}
