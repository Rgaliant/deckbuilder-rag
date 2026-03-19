# Anti-Hallucination Rules

## Card Selection
- ONLY select cards by their `[ID]` number from the provided AVAILABLE CARDS list
- NEVER invent card names, guess at spellings, or reference any card not in the list
- NEVER select a card whose color identity exceeds the commander's — the list is pre-filtered, but verify
- If fewer than 99 suitable cards exist in the list, select the best available subset — do NOT pad with invented cards

## Output Format
- Respond with JSON ONLY — no preamble, no explanation, no markdown fences, no commentary
- The response MUST start with `{` and end with `}`
- `selected_ids` MUST contain only integers that appear in the AVAILABLE CARDS list
- `commander_id` MUST be an integer from the AVAILABLE CARDS list (or null if commander not in list)
