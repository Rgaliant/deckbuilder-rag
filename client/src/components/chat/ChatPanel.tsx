import { MessageList } from "./MessageList";
import { ChatInput } from "./ChatInput";
import { ValidationBanner } from "./ValidationBanner";
import type { ChatMessage, ValidationResult } from "../../types/api";

interface Props {
  sessionId: string | null;
  messages: ChatMessage[];
  isLoading: boolean;
  validation: ValidationResult | null;
  onSend: (text: string) => void;
  onNewSession: () => void;
}

export function ChatPanel({ sessionId, messages, isLoading, validation, onSend, onNewSession }: Props) {
  return (
    <div className="flex flex-col h-full min-h-0">
      {/* Header */}
      <div className="flex items-center justify-between px-4 py-3 border-b border-[#0f3460]">
        <div className="flex items-center gap-2">
          <span className="text-[#e94560] font-bold text-sm">⚔</span>
          <span className="text-[#e0e0e0] font-semibold text-sm">Commander Builder</span>
          {sessionId && (
            <span className="text-[10px] text-[#8892a4] font-mono bg-[#0f3460] px-1.5 py-0.5 rounded">
              {sessionId.slice(0, 8)}…
            </span>
          )}
        </div>
        <button
          onClick={onNewSession}
          className="text-xs text-[#8892a4] hover:text-[#e94560] transition-colors"
        >
          + New Session
        </button>
      </div>

      {/* Messages */}
      <MessageList messages={messages} isLoading={isLoading} />

      {/* Validation */}
      <ValidationBanner validation={validation} />

      {/* Input */}
      <ChatInput onSend={onSend} disabled={isLoading || !sessionId} />
    </div>
  );
}
