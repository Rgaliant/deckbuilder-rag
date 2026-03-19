import { useState, useRef, type KeyboardEvent } from "react";
import { Spinner } from "../common/Spinner";

interface Props {
  onSend: (text: string) => void;
  disabled?: boolean;
}

const SUGGESTIONS = [
  "Build me a bracket 2 Aesi landfall deck",
  "Make a Meren reanimator deck at bracket 3",
  "I want a casual Krenko goblin tokens deck",
  "Build a bracket 4 CEDH combo deck",
];

export function ChatInput({ onSend, disabled }: Props) {
  const [value, setValue] = useState("");
  const textareaRef = useRef<HTMLTextAreaElement>(null);

  const submit = () => {
    const text = value.trim();
    if (!text || disabled) return;
    onSend(text);
    setValue("");
    if (textareaRef.current) textareaRef.current.style.height = "auto";
  };

  const handleKey = (e: KeyboardEvent<HTMLTextAreaElement>) => {
    if (e.key === "Enter" && !e.shiftKey) {
      e.preventDefault();
      submit();
    }
  };

  const handleInput = () => {
    const el = textareaRef.current;
    if (el) {
      el.style.height = "auto";
      el.style.height = `${Math.min(el.scrollHeight, 120)}px`;
    }
  };

  return (
    <div className="border-t border-[#0f3460] p-3 space-y-2">
      {/* Suggestion chips */}
      {!value && (
        <div className="flex flex-wrap gap-1.5">
          {SUGGESTIONS.map((s) => (
            <button
              key={s}
              onClick={() => setValue(s)}
              disabled={disabled}
              className="text-xs px-2 py-1 rounded-full bg-[#0f3460] text-[#8892a4] hover:text-[#c9a84c] hover:bg-[#0f3460]/80 transition-colors truncate max-w-[200px] disabled:opacity-40"
            >
              {s}
            </button>
          ))}
        </div>
      )}

      <div className="flex items-end gap-2">
        <textarea
          ref={textareaRef}
          value={value}
          onChange={(e) => setValue(e.target.value)}
          onKeyDown={handleKey}
          onInput={handleInput}
          placeholder="Describe the Commander deck you want to build…"
          rows={1}
          disabled={disabled}
          className="flex-1 resize-none bg-[#0f3460] text-[#e0e0e0] placeholder-[#8892a4] rounded-lg px-3 py-2.5 text-sm outline-none focus:ring-1 focus:ring-[#e94560] disabled:opacity-50 transition-all overflow-hidden"
        />
        <button
          onClick={submit}
          disabled={disabled || !value.trim()}
          className="flex-shrink-0 w-10 h-10 rounded-lg bg-[#e94560] text-white flex items-center justify-center hover:bg-[#e94560]/80 disabled:opacity-40 disabled:cursor-not-allowed transition-colors"
        >
          {disabled ? (
            <Spinner size="sm" />
          ) : (
            <svg className="w-4 h-4" viewBox="0 0 20 20" fill="currentColor">
              <path d="M10.894 2.553a1 1 0 00-1.788 0l-7 14a1 1 0 001.169 1.409l5-1.429A1 1 0 009 15.571V11a1 1 0 112 0v4.571a1 1 0 00.725.962l5 1.428a1 1 0 001.17-1.408l-7-14z" />
            </svg>
          )}
        </button>
      </div>
      <p className="text-[10px] text-[#8892a4] text-center">
        Enter to send · Shift+Enter for newline
      </p>
    </div>
  );
}
