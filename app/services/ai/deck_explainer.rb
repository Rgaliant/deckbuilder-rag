module Ai
  class DeckExplainer
    include JsonExtractor
    def initialize(claude_client, token_budget)
      @claude = claude_client
      @budget = token_budget
    end

    def call(built_deck, validation_result, intent)
      return default_explanation if built_deck.card_names.empty?

      categories_summary = built_deck.categories.map do |cat, names|
        "#{cat}: #{names.first(3).join(', ')}#{names.size > 3 ? " +#{names.size - 3} more" : ""}"
      end.join("\n")

      prompt = <<~PROMPT
        #{Ai::PromptContext.commander_rules}

        #{Ai::PromptContext.query_optimization}

        Explain this Commander deck in an engaging way for the player.

        Commander: #{built_deck.commander&.name || "Unknown"}
        Bracket: #{intent.bracket || 2}
        Play Styles: #{intent.play_styles.join(', ')}
        Total Cards: #{built_deck.card_names.size + 1}

        Card Categories:
        #{categories_summary}

        #{validation_result.warnings.any? ? "Notes: #{validation_result.warnings.join('. ')}" : ""}

        Provide:
        1. A 2-3 sentence strategy overview
        2. Key synergies to watch for
        3. A brief mulligan guide (what opening hands to keep)
        4. Tips for the target bracket

        Keep it friendly and practical. Format as JSON:
        {
          "strategy_notes": "...",
          "key_synergies": ["synergy 1", "synergy 2", ...],
          "mulligan_guide": "...",
          "bracket_tips": "..."
        }
      PROMPT

      response = @claude.messages(
        messages: [{ role: "user", content: prompt }],
        **@budget.budget_for(:deck_explainer)
      )
      @budget.track!(response)

      text = response.dig("content", 0, "text") || "{}"
      parsed = extract_json(text)
      parsed.is_a?(Hash) ? parsed : default_explanation
    rescue => e
      Rails.logger.error "DeckExplainer error: #{e.message}"
      default_explanation
    end

    private

    def default_explanation
      {
        "strategy_notes" => "A Commander deck built to your specifications.",
        "key_synergies" => [],
        "mulligan_guide" => "Keep hands with 3-4 lands and at least 2 spells.",
        "bracket_tips" => "Adjust based on your playgroup's power level."
      }
    end
  end
end
