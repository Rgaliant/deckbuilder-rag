/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{ts,tsx}"],
  theme: {
    extend: {
      colors: {
        mtg: {
          bg: "#1a1a2e",
          panel: "#16213e",
          card: "#0f3460",
          accent: "#e94560",
          gold: "#c9a84c",
          text: "#e0e0e0",
          muted: "#8892a4",
        },
        mana: {
          W: "#f9fafb",
          U: "#3b82f6",
          B: "#1f2937",
          R: "#ef4444",
          G: "#16a34a",
          C: "#9ca3af",
        },
      },
    },
  },
  plugins: [],
}

