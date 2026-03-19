import { ColorPip } from "../common/ColorPip";
import { ManaCost } from "../common/ManaCost";
import type { CardMinimal } from "../../types/api";

export function CommanderCard({ card }: { card: CardMinimal }) {
  return (
    <div className="p-3 border-b border-[#0f3460] bg-[#0a1628]">
      {card.image_url && (
        <img
          src={card.image_url}
          alt={card.name}
          className="w-[21rem] max-w-full rounded-lg shadow-md mb-2"
          loading="lazy"
        />
      )}
      <div className="flex items-start justify-between gap-3">
        <div className="space-y-1 min-w-0">
          <h3 className="text-[#c9a84c] font-bold text-sm leading-tight">{card.name}</h3>
          <p className="text-[#8892a4] text-xs">{card.type_line}</p>
          <div className="flex items-center gap-2 flex-wrap">
            <div className="flex gap-1">
              {card.color_identity.map((c) => (
                <ColorPip key={c} color={c} />
              ))}
            </div>
            <span className="inline-block text-[10px] px-1.5 py-0.5 rounded bg-[#e94560]/20 text-[#e94560] border border-[#e94560]/30">
              COMMANDER
            </span>
          </div>
          {card.scryfall_uri && (
            <a
              href={card.scryfall_uri}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-block text-[10px] text-[#8892a4] hover:text-[#c9a84c] underline underline-offset-2 transition-colors"
            >
              View on Scryfall ↗
            </a>
          )}
        </div>
        <div className="flex flex-col items-end gap-2 flex-shrink-0">
          {card.mana_cost && (
            <div className="flex flex-col items-end gap-1">
              <p className="text-[10px] text-[#8892a4] uppercase tracking-wider">Cost</p>
              <ManaCost cost={card.mana_cost} size="lg" />
            </div>
          )}
          {card.price_usd && (
            <div className="flex flex-col items-end gap-0.5">
              <p className="text-[10px] text-[#8892a4] uppercase tracking-wider">Market</p>
              <p className="text-sm font-bold text-[#c9a84c]">${card.price_usd}</p>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
