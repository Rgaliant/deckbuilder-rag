import { CardRow } from "./CardRow";
import type { CardMinimal } from "../../types/api";

const CATEGORY_LABELS: Record<string, string> = {
  commander: "Commander",
  land: "Lands",
  lands: "Lands",
  ramp: "Ramp",
  card_draw: "Card Draw",
  removal: "Removal",
  interaction: "Interaction",
  counterspell: "Counterspells",
  threat: "Threats",
  creature: "Creatures",
  finisher: "Finishers",
  utility: "Utility",
  other: "Other",
};

const CATEGORY_ICONS: Record<string, string> = {
  land: "🏔", lands: "🏔", ramp: "💎", card_draw: "📚",
  removal: "💥", interaction: "🛡", counterspell: "🚫",
  threat: "⚔", creature: "🐉", finisher: "🏆", utility: "🔧", other: "✨",
};

interface Props {
  category: string;
  cardNames: string[];
  allCards: CardMinimal[];
  onSelectCard: (card: CardMinimal) => void;
}

export function CategoryGroup({ category, cardNames, allCards, onSelectCard }: Props) {
  const label = CATEGORY_LABELS[category] ?? category.replace(/_/g, " ").replace(/\b\w/g, (c) => c.toUpperCase());
  const icon = CATEGORY_ICONS[category] ?? "✨";

  // Match card names to full card objects for image/mana display
  const cardMap = new Map(allCards.map((c) => [c.name, c]));
  const cards = cardNames.map((name) => cardMap.get(name) ?? {
    id: name, scryfall_id: name, name, mana_cost: null,
    type_line: "", color_identity: [], rarity: "common", image_url: null,
    price_usd: null, scryfall_uri: null,
  } as CardMinimal);

  if (cards.length === 0) return null;

  return (
    <details className="group/cat" open={category !== "utility" && category !== "other"}>
      <summary className="flex items-center gap-2 px-2 py-1.5 cursor-pointer hover:bg-[#0f3460]/30 rounded select-none list-none">
        <span className="text-sm">{icon}</span>
        <span className="text-xs font-semibold text-[#8892a4] uppercase tracking-wider flex-1">
          {label}
        </span>
        <span className="text-[10px] text-[#8892a4] bg-[#0f3460] px-1.5 py-0.5 rounded-full">
          {cards.length}
        </span>
        <span className="text-[#8892a4] text-xs group-open/cat:rotate-90 transition-transform">▶</span>
      </summary>
      <div className="mt-0.5">
        {cards.map((card) => (
          <CardRow key={card.id ?? card.name} card={card} onSelect={onSelectCard} />
        ))}
      </div>
    </details>
  );
}
