import type { ReactNode } from "react";

interface Props {
  chatPanel: ReactNode;
  deckPanel: ReactNode;
  hasDeck: boolean;
  onClearKey: () => void;
}

export function AppShell({ chatPanel, deckPanel, hasDeck, onClearKey }: Props) {
  return (
    <div className="flex flex-col h-screen bg-[#1a1a2e] text-[#e0e0e0]">
      {/* Top bar */}
      <header className="flex items-center justify-between px-4 py-2 bg-[#16213e] border-b border-[#0f3460] flex-shrink-0">
        <div className="flex items-center gap-2">
          <span className="text-xl">⚔️</span>
          <span className="text-[#c9a84c] font-bold tracking-wide text-sm">MTG Commander Builder</span>
          <span className="text-[10px] text-[#8892a4] border border-[#0f3460] px-1.5 py-0.5 rounded">RAG</span>
        </div>
        <div className="flex items-center gap-3">
          <div className="flex items-center gap-1.5 text-[10px] text-[#8892a4]">
            <span className="w-1.5 h-1.5 rounded-full bg-green-500 animate-pulse" />
            <span>Connected</span>
          </div>
          <button
            onClick={onClearKey}
            className="text-[10px] text-[#8892a4] hover:text-[#e94560] transition-colors flex items-center gap-1"
            title="Change API key"
          >
            <svg className="w-3 h-3" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 7a2 2 0 012 2m4 0a6 6 0 01-7.743 5.743L11 17H9v2H7v2H4a1 1 0 01-1-1v-2.586a1 1 0 01.293-.707l5.964-5.964A6 6 0 1121 9z" />
            </svg>
            API Key
          </button>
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
