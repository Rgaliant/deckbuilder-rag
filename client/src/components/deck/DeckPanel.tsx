import { useState } from "react";
import { CommanderCard } from "./CommanderCard";
import { CategoryGroup } from "./CategoryGroup";
import type { DeckResponse } from "../../types/api";
import { cn } from "../../utils/cn";

const CATEGORY_ORDER = [
  "ramp", "card_draw", "removal", "interaction", "counterspell",
  "threat", "creature", "finisher", "land", "lands", "utility", "other",
];

interface Props {
  deck: DeckResponse | null;
}

type Tab = "cards" | "strategy" | "mulligan";

export function DeckPanel({ deck }: Props) {
  const [activeTab, setActiveTab] = useState<Tab>("cards");

  if (!deck) {
    return (
      <div className="flex flex-col items-center justify-center h-full p-8 text-center space-y-4 border-l border-[#0f3460]">
        <div className="text-5xl opacity-30">🃏</div>
        <p className="text-[#8892a4] text-sm">Your deck will appear here after asking the AI to build one.</p>
      </div>
    );
  }

  const sortedCategories = Object.entries(deck.categories).sort(([a], [b]) => {
    const ai = CATEGORY_ORDER.indexOf(a);
    const bi = CATEGORY_ORDER.indexOf(b);
    return (ai === -1 ? 99 : ai) - (bi === -1 ? 99 : bi);
  });

  const totalCards = deck.cards.length + (deck.commander ? 1 : 0);

  return (
    <div className="flex flex-col h-full min-h-0 border-l border-[#0f3460]">
      {/* Deck header */}
      <div className="px-3 py-2 border-b border-[#0f3460]">
        <div className="flex items-center justify-between">
          <span className="text-[#c9a84c] font-bold text-sm">
            {deck.commander?.name ?? "Deck"}
          </span>
          <span className="text-[10px] text-[#8892a4] bg-[#0f3460] px-2 py-0.5 rounded-full">
            {totalCards} cards
          </span>
        </div>
      </div>

      {/* Commander */}
      {deck.commander && <CommanderCard card={deck.commander} />}

      {/* Tabs */}
      <div className="flex border-b border-[#0f3460]">
        {(["cards", "strategy", "mulligan"] as Tab[]).map((tab) => (
          <button
            key={tab}
            onClick={() => setActiveTab(tab)}
            className={cn(
              "flex-1 py-2 text-xs font-medium transition-colors",
              activeTab === tab
                ? "text-[#e94560] border-b-2 border-[#e94560]"
                : "text-[#8892a4] hover:text-[#e0e0e0]"
            )}
          >
            {tab.charAt(0).toUpperCase() + tab.slice(1)}
          </button>
        ))}
      </div>

      {/* Tab content */}
      <div className="flex-1 overflow-y-auto">
        {activeTab === "cards" && (
          <div className="py-1">
            {sortedCategories.map(([category, cardNames]) => (
              <CategoryGroup
                key={category}
                category={category}
                cardNames={cardNames}
                allCards={deck.cards}
              />
            ))}
          </div>
        )}

        {activeTab === "strategy" && (
          <div className="p-4 space-y-4 text-sm text-[#e0e0e0]">
            {deck.explanation?.strategy_notes && (
              <div>
                <h4 className="text-[#c9a84c] font-semibold mb-2 text-xs uppercase tracking-wider">Strategy</h4>
                <p className="leading-relaxed text-[#8892a4]">{deck.explanation.strategy_notes}</p>
              </div>
            )}
            {deck.explanation?.key_synergies && deck.explanation.key_synergies.length > 0 && (
              <div>
                <h4 className="text-[#c9a84c] font-semibold mb-2 text-xs uppercase tracking-wider">Key Synergies</h4>
                <ul className="space-y-1">
                  {deck.explanation.key_synergies.map((s, i) => (
                    <li key={i} className="text-[#8892a4] flex gap-2">
                      <span className="text-[#e94560]">•</span>
                      <span>{s}</span>
                    </li>
                  ))}
                </ul>
              </div>
            )}
            {deck.explanation?.bracket_tips && (
              <div>
                <h4 className="text-[#c9a84c] font-semibold mb-2 text-xs uppercase tracking-wider">Bracket Tips</h4>
                <p className="leading-relaxed text-[#8892a4]">{deck.explanation.bracket_tips}</p>
              </div>
            )}
            {!deck.explanation?.strategy_notes && !deck.explanation?.bracket_tips && (
              <p className="text-[#8892a4] italic">No strategy notes available yet.</p>
            )}
          </div>
        )}

        {activeTab === "mulligan" && (
          <div className="p-4 text-sm text-[#e0e0e0]">
            <h4 className="text-[#c9a84c] font-semibold mb-2 text-xs uppercase tracking-wider">Mulligan Guide</h4>
            {deck.explanation?.mulligan_guide ? (
              <p className="leading-relaxed text-[#8892a4]">{deck.explanation.mulligan_guide}</p>
            ) : (
              <p className="text-[#8892a4] italic">No mulligan guide available.</p>
            )}
          </div>
        )}
      </div>
    </div>
  );
}
