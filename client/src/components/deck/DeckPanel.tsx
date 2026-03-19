import { useState } from "react";
import { CommanderCard } from "./CommanderCard";
import { CategoryGroup } from "./CategoryGroup";
import { ManaCost } from "../common/ManaCost";
import type { DeckResponse, CardMinimal } from "../../types/api";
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
  const [selectedCard, setSelectedCard] = useState<CardMinimal | null>(null);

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

      {/* Card preview — shows selected card or falls back to commander */}
      {selectedCard ? (
        <div className="relative p-3 bg-[#0a1628] border-b border-[#0f3460]">
          <button
            onClick={() => setSelectedCard(null)}
            className="absolute top-2 right-2 z-10 text-[#8892a4] hover:text-[#e0e0e0] text-sm leading-none bg-[#0a1628]/80 rounded-full w-6 h-6 flex items-center justify-center"
            title="Back to commander"
          >
            ✕
          </button>
          {selectedCard.image_url && (
            <img
              src={selectedCard.image_url}
              alt={selectedCard.name}
              className="w-[21rem] max-w-full rounded-lg shadow-lg mb-2"
            />
          )}
          <div className="flex items-start justify-between gap-3 pr-6">
            <div className="space-y-1 min-w-0">
              <p className="text-[#e0e0e0] font-bold text-sm leading-tight">{selectedCard.name}</p>
              <p className="text-[#8892a4] text-xs">{selectedCard.type_line}</p>
              <span className={cn(
                "inline-block text-[10px] capitalize px-1.5 py-0.5 rounded border",
                selectedCard.rarity === "mythic" ? "text-orange-400 border-orange-400/30 bg-orange-400/10" :
                selectedCard.rarity === "rare" ? "text-yellow-400 border-yellow-400/30 bg-yellow-400/10" :
                selectedCard.rarity === "uncommon" ? "text-gray-300 border-gray-300/30 bg-gray-300/10" :
                "text-gray-400 border-gray-400/30 bg-gray-400/10"
              )}>
                {selectedCard.rarity}
              </span>
              {selectedCard.scryfall_uri && (
                <a
                  href={selectedCard.scryfall_uri}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="block text-[10px] text-[#8892a4] hover:text-[#c9a84c] underline underline-offset-2 transition-colors"
                >
                  View on Scryfall ↗
                </a>
              )}
            </div>
            <div className="flex flex-col items-end gap-2 flex-shrink-0">
              {selectedCard.mana_cost && (
                <div className="flex flex-col items-end gap-1">
                  <p className="text-[10px] text-[#8892a4] uppercase tracking-wider">Cost</p>
                  <ManaCost cost={selectedCard.mana_cost} size="lg" />
                </div>
              )}
              {selectedCard.price_usd && (
                <div className="flex flex-col items-end gap-0.5">
                  <p className="text-[10px] text-[#8892a4] uppercase tracking-wider">Market</p>
                  <p className="text-sm font-bold text-[#c9a84c]">${selectedCard.price_usd}</p>
                </div>
              )}
            </div>
          </div>
        </div>
      ) : (
        deck.commander && <CommanderCard card={deck.commander} />
      )}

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
            {/* Commander entry — always at the top, click to restore preview */}
            {deck.commander && (
              <div
                className={cn(
                  "flex items-center gap-2 py-1.5 px-2 mx-1 mb-1 rounded cursor-pointer transition-colors border",
                  selectedCard === null
                    ? "border-[#c9a84c]/40 bg-[#c9a84c]/10"
                    : "border-transparent hover:bg-[#0f3460]/50"
                )}
                onClick={() => setSelectedCard(null)}
              >
                <span className="text-sm">👑</span>
                <span className="text-xs font-semibold text-[#c9a84c] uppercase tracking-wider flex-1 truncate">
                  {deck.commander.name}
                </span>
                <span className="text-[10px] text-[#8892a4] bg-[#0f3460] px-1.5 py-0.5 rounded-full flex-shrink-0">
                  Commander
                </span>
              </div>
            )}
            {sortedCategories.map(([category, cardNames]) => (
              <CategoryGroup
                key={category}
                category={category}
                cardNames={cardNames}
                allCards={deck.cards}
                onSelectCard={setSelectedCard}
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
