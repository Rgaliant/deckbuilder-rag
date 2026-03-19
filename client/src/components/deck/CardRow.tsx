import { ManaCost } from "../common/ManaCost";
import type { CardMinimal } from "../../types/api";

const RARITY_COLORS: Record<string, string> = {
  common: "text-gray-400",
  uncommon: "text-gray-300",
  rare: "text-yellow-400",
  mythic: "text-orange-400",
  special: "text-purple-400",
};

interface Props {
  card: CardMinimal;
  onSelect?: (card: CardMinimal) => void;
}

export function CardRow({ card, onSelect }: Props) {
  return (
    <div
      className="group relative flex items-center gap-2 py-1 px-2 rounded hover:bg-[#0f3460]/50 transition-colors cursor-pointer"
      onClick={() => onSelect?.(card)}
    >
      {/* Card image tooltip on hover */}
      {card.image_url && (
        <div className="absolute left-full top-0 z-50 ml-2 opacity-0 group-hover:opacity-100 transition-opacity pointer-events-none">
          <img
            src={card.image_url}
            alt={card.name}
            className="w-40 rounded-lg shadow-xl border border-[#0f3460]"
            loading="lazy"
          />
        </div>
      )}

      <span className={`text-[10px] w-12 text-right flex-shrink-0 ${RARITY_COLORS[card.rarity] ?? "text-gray-400"}`}>
        {card.rarity?.slice(0, 1).toUpperCase()}
      </span>

      <span className="text-xs text-[#e0e0e0] flex-1 truncate">{card.name}</span>

      <ManaCost cost={card.mana_cost} />
    </div>
  );
}
