module Ai
  module JsonExtractor
    # Strips markdown code fences before parsing JSON.
    # Claude sometimes wraps responses in ```json ... ``` despite instructions.
    def extract_json(text)
      # 1. Strip markdown code fences if present
      stripped = text.strip
        .sub(/\A```(?:json)?\s*/i, "")
        .sub(/\s*```\s*\z/i, "")
        .strip

      JSON.parse(stripped)
    rescue JSON::ParserError
      # 2. Find the first balanced { } block (handles prose before/after JSON)
      json_str = extract_balanced_braces(text)
      raise unless json_str
      JSON.parse(json_str)
    end

    private

    # Scans character-by-character to find the first complete JSON object.
    # More reliable than a greedy regex which can grab unbalanced content.
    def extract_balanced_braces(text)
      depth = 0
      start_idx = nil
      text.each_char.with_index do |char, i|
        if char == "{"
          start_idx ||= i
          depth += 1
        elsif char == "}"
          depth -= 1
          return text[start_idx..i] if depth == 0 && start_idx
        end
      end
      nil
    end
  end
end
