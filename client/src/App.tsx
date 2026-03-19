import { AppShell } from "./components/layout/AppShell";
import { ChatPanel } from "./components/chat/ChatPanel";
import { DeckPanel } from "./components/deck/DeckPanel";
import { useSession } from "./hooks/useSession";
import { Spinner } from "./components/common/Spinner";

export default function App() {
  const {
    sessionId,
    messages,
    isLoading,
    error,
    currentDeck,
    validation,
    sendMessage,
    newSession,
  } = useSession();

  if (error && !sessionId) {
    return (
      <div className="flex flex-col items-center justify-center h-screen bg-[#1a1a2e] text-[#e0e0e0] gap-4">
        <div className="text-5xl">⚠️</div>
        <p className="text-[#e94560] font-semibold">Failed to connect</p>
        <p className="text-[#8892a4] text-sm max-w-xs text-center">{error}</p>
        <p className="text-[#8892a4] text-xs">Make sure the Rails API is running on port 3000</p>
        <button
          onClick={() => window.location.reload()}
          className="px-4 py-2 bg-[#e94560] text-white rounded-lg text-sm hover:bg-[#e94560]/80 transition-colors"
        >
          Retry
        </button>
      </div>
    );
  }

  if (!sessionId && isLoading) {
    return (
      <div className="flex flex-col items-center justify-center h-screen bg-[#1a1a2e] text-[#e0e0e0] gap-4">
        <Spinner size="lg" />
        <p className="text-[#8892a4] text-sm">Connecting to server…</p>
      </div>
    );
  }

  return (
    <AppShell
      hasDeck={!!currentDeck}
      chatPanel={
        <ChatPanel
          sessionId={sessionId}
          messages={messages}
          isLoading={isLoading}
          validation={validation}
          onSend={sendMessage}
          onNewSession={newSession}
        />
      }
      deckPanel={<DeckPanel deck={currentDeck} />}
    />
  );
}
