const COLOR_STYLES: Record<string, string> = {
  W: "bg-yellow-50 border border-yellow-300 text-yellow-800",
  U: "bg-blue-500 text-white",
  B: "bg-gray-800 text-white border border-gray-500",
  R: "bg-red-500 text-white",
  G: "bg-green-600 text-white",
  C: "bg-gray-500 text-white",
};

const COLOR_LABELS: Record<string, string> = {
  W: "W", U: "U", B: "B", R: "R", G: "G", C: "C",
};

export function ColorPip({ color }: { color: string }) {
  const style = COLOR_STYLES[color] ?? "bg-gray-600 text-white";
  return (
    <span
      className={`inline-flex items-center justify-center w-5 h-5 rounded-full text-xs font-bold ${style}`}
      title={color}
    >
      {COLOR_LABELS[color] ?? color}
    </span>
  );
}
