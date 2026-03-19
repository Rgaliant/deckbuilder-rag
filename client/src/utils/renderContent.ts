// Minimal markdown-like renderer: bold, line breaks, bullet points
export function renderLines(content: string): string[] {
  return content.split("\n").filter((line) => line.trim() !== "");
}

export function boldify(text: string): Array<{ text: string; bold: boolean }> {
  const parts: Array<{ text: string; bold: boolean }> = [];
  const segments = text.split(/\*\*([^*]+)\*\*/g);
  segments.forEach((seg, i) => {
    parts.push({ text: seg, bold: i % 2 === 1 });
  });
  return parts;
}
