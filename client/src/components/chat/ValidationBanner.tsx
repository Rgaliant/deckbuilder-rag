import type { ValidationResult } from "../../types/api";

export function ValidationBanner({ validation }: { validation: ValidationResult | null }) {
  if (!validation) return null;
  if (validation.valid && validation.warnings.length === 0) return null;

  const hasErrors = validation.errors.length > 0;
  const items = hasErrors ? validation.errors : validation.warnings;

  return (
    <div
      className={`mx-3 mb-2 px-3 py-2 rounded-lg text-xs border ${
        hasErrors
          ? "bg-red-900/30 border-red-800/50 text-red-300"
          : "bg-yellow-900/30 border-yellow-800/50 text-yellow-300"
      }`}
    >
      <span className="font-semibold">{hasErrors ? "⚠ Deck Issues: " : "ℹ Notes: "}</span>
      {items.join(" · ")}
    </div>
  );
}
