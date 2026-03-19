import { boldify, renderLines } from "../../utils/renderContent";
import type { ChatMessage } from "../../types/api";

function InlineContent({ text }: { text: string }) {
  const parts = boldify(text);
  return (
    <>
      {parts.map((p, i) =>
        p.bold ? <strong key={i}>{p.text}</strong> : <span key={i}>{p.text}</span>
      )}
    </>
  );
}

export function MessageBubble({ message }: { message: ChatMessage }) {
  const isUser = message.role === "user";
  const isSystem = message.role === "system";

  if (isSystem) {
    return (
      <div className="flex justify-center my-2">
        <div className="text-xs text-red-400 bg-red-900/20 border border-red-800/30 rounded px-3 py-1.5 max-w-sm text-center italic">
          {message.content}
        </div>
      </div>
    );
  }

  return (
    <div className={`flex ${isUser ? "justify-end" : "justify-start"} mb-3`}>
      {!isUser && (
        <div className="w-7 h-7 rounded-full bg-[#e94560] flex items-center justify-center text-white text-xs font-bold mr-2 flex-shrink-0 mt-0.5">
          AI
        </div>
      )}
      <div
        className={`max-w-[80%] rounded-2xl px-4 py-2.5 text-sm ${
          isUser
            ? "bg-[#0f3460] text-[#e0e0e0] rounded-tr-sm"
            : "bg-[#16213e] text-[#e0e0e0] border border-[#0f3460] rounded-tl-sm"
        }`}
      >
        {renderLines(message.content).map((line, i) => (
          <p key={i} className={`${i > 0 ? "mt-1.5" : ""} leading-relaxed`}>
            <InlineContent text={line} />
          </p>
        ))}
        {message.latency_ms && (
          <p className="text-[10px] text-[#8892a4] mt-1.5 text-right">
            {message.latency_ms}ms
          </p>
        )}
      </div>
    </div>
  );
}
