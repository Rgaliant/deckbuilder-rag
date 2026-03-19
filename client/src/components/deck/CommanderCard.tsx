import { ColorPip } from "../common/ColorPip";
import { ManaCost } from "../common/ManaCost";
import type { CardMinimal } from "../../types/api";

export function CommanderCard({ card }: { card: CardMinimal }) {
  return (
    <div className="p-3 border-b border-[#0f3460]">
      <div className="flex gap-3">
        {card.image_url && (
          <img
            src={card.image_url}
            alt={card.name}
            className="w-20 rounded-lg flex-shrink-0 shadow-md"
            loading="lazy"
          />
        )}
        <div className="flex-1 min-w-0 space-y-1">
          <div className="flex items-start justify-between gap-1">
            <h3 className="text-[#c9a84c] font-bold text-sm leading-tight">{card.name}</h3>
            <ManaCost cost={card.mana_cost} />
          </div>
          <p className="text-[#8892a4] text-xs">{card.type_line}</p>
          <div className="flex gap-1 flex-wrap">
            {card.color_identity.map((c) => (
              <ColorPip key={c} color={c} />
            ))}
          </div>
          <span className="inline-block text-[10px] px-1.5 py-0.5 rounded bg-[#e94560]/20 text-[#e94560] border border-[#e94560]/30">
            COMMANDER
          </span>
        </div>
      </div>
    </div>
  );
}
