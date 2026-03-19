import { useState } from "react";

interface Props {
  onSave: (key: string) => void;
}

export function ApiKeySetup({ onSave }: Props) {
  const [value, setValue] = useState("");
  const [error, setError] = useState("");
  const [showKey, setShowKey] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const key = value.trim();
    if (!key.startsWith("sk-ant-")) {
      setError("Key should start with sk-ant-");
      return;
    }
    onSave(key);
  };

  return (
    <div className="flex items-center justify-center min-h-screen bg-[#1a1a2e] p-4">
      <div className="w-full max-w-md">
        {/* Logo */}
        <div className="text-center mb-8">
          <div className="text-5xl mb-3">⚔️</div>
          <h1 className="text-[#c9a84c] font-bold text-2xl tracking-wide">MTG Commander Builder</h1>
          <p className="text-[#8892a4] text-sm mt-1">Powered by Claude AI</p>
        </div>

        {/* Card */}
        <div className="bg-[#16213e] border border-[#0f3460] rounded-2xl p-6 shadow-xl">
          <h2 className="text-[#e0e0e0] font-semibold text-lg mb-1">Enter your API key</h2>
          <p className="text-[#8892a4] text-sm mb-5">
            This app uses your own Anthropic API key to build decks. Your key is stored locally in your browser and never sent to any server other than Anthropic.
          </p>

          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label className="block text-xs text-[#8892a4] mb-1.5 font-medium">
                Anthropic API Key
              </label>
              <div className="relative">
                <input
                  type={showKey ? "text" : "password"}
                  value={value}
                  onChange={(e) => { setValue(e.target.value); setError(""); }}
                  placeholder="sk-ant-api03-..."
                  className="w-full bg-[#0f3460] text-[#e0e0e0] placeholder-[#8892a4] rounded-lg px-3 py-2.5 pr-10 text-sm outline-none focus:ring-1 focus:ring-[#e94560] font-mono"
                  autoFocus
                />
                <button
                  type="button"
                  onClick={() => setShowKey((v) => !v)}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-[#8892a4] hover:text-[#e0e0e0] transition-colors"
                >
                  {showKey ? (
                    <svg className="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M13.875 18.825A10.05 10.05 0 0112 19c-4.478 0-8.268-2.943-9.543-7a9.97 9.97 0 011.563-3.029m5.858.908a3 3 0 114.243 4.243M9.878 9.878l4.242 4.242M9.88 9.88l-3.29-3.29m7.532 7.532l3.29 3.29M3 3l3.59 3.59m0 0A9.953 9.953 0 0112 5c4.478 0 8.268 2.943 9.543 7a10.025 10.025 0 01-4.132 5.411m0 0L21 21" />
                    </svg>
                  ) : (
                    <svg className="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
                    </svg>
                  )}
                </button>
              </div>
              {error && <p className="text-red-400 text-xs mt-1.5">{error}</p>}
            </div>

            <button
              type="submit"
              disabled={!value.trim()}
              className="w-full py-2.5 bg-[#e94560] text-white rounded-lg font-semibold text-sm hover:bg-[#e94560]/80 disabled:opacity-40 disabled:cursor-not-allowed transition-colors"
            >
              Start Building Decks
            </button>
          </form>

          {/* Help */}
          <div className="mt-4 pt-4 border-t border-[#0f3460] text-xs text-[#8892a4] space-y-1">
            <p>
              Don't have a key?{" "}
              <a
                href="https://console.anthropic.com/settings/keys"
                target="_blank"
                rel="noopener noreferrer"
                className="text-[#c9a84c] hover:underline"
              >
                Get one from console.anthropic.com
              </a>
            </p>
            <p className="text-[#8892a4]/60">
              Usage is billed to your Anthropic account. Deck generation typically costs ~$0.02–0.05.
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}
