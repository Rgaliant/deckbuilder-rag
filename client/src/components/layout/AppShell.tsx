import type { ReactNode } from "react";

interface Props {
  chatPanel: ReactNode;
  deckPanel: ReactNode;
  hasDeck: boolean;
}

export function AppShell({ chatPanel, deckPanel, hasDeck }: Props) {
  return (
    <div className="flex flex-col h-screen bg-[#1a1a2e] text-[#e0e0e0]">
      {/* Top bar */}
      <header className="flex items-center justify-between px-4 py-2 bg-[#16213e] border-b border-[#0f3460] flex-shrink-0">
        <div className="flex items-center gap-2">
          <span className="text-xl">⚔️</span>
          <span className="text-[#c9a84c] font-bold tracking-wide text-sm">MTG Commander Builder</span>
          <span className="text-[10px] text-[#8892a4] border border-[#0f3460] px-1.5 py-0.5 rounded">RAG</span>
        </div>
        <div className="flex items-center gap-2 text-[10px] text-[#8892a4]">
          <span className="w-1.5 h-1.5 rounded-full bg-green-500 animate-pulse" />
          <span>API Connected</span>
        </div>
      </header>

      {/* Main area: chat + deck side by side (stacked on mobile) */}
      <div className="flex flex-1 min-h-0 flex-col md:flex-row">
        {/* Chat panel */}
        <div className={`flex flex-col min-h-0 ${hasDeck ? "md:w-[55%]" : "w-full"} transition-all duration-300`}>
          {chatPanel}
        </div>

        {/* Deck panel - slides in */}
        <div
          className={`flex-shrink-0 min-h-0 overflow-hidden transition-all duration-300 ${
            hasDeck ? "md:flex-1 h-[50vh] md:h-auto" : "md:w-0 h-0 md:h-auto"
          }`}
        >
          {deckPanel}
        </div>
      </div>
    </div>
  );
}
