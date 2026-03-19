module Ai
  class IntentAnalyzer
    include JsonExtractor
    ParsedIntent = Data.define(
      :commander,
      :bracket,
      :play_styles,
      :constraints,
      :raw_message
    )

    SYSTEM_PROMPT = <<~PROMPT
      You are an expert Magic: The Gathering Commander format analyst.
      Extract structured intent from user messages about building Commander decks.

      Respond with valid JSON only (no markdown). Schema:
      {
        "commander": "Card name or null",
        "bracket": 1-4 or null,
        "play_styles": ["landfall", "tokens", "combo", "aggro", "control", "stax", "reanimator", "spellslinger", etc.],
        "constraints": {
          "budget_usd": number or null,
          "exclude_cards": ["card name", ...],
          "include_cards": ["card name", ...],
          "color_identity": ["W","U","B","R","G"] or null
        }
      }

      Bracket meanings: 1=Precon/Exhibition, 2=Casual/Core, 3=Upgraded/Focused, 4=CEDH/Optimized
    PROMPT

    def initialize(claude_client, token_budget)
      @claude = claude_client
      @budget = token_budget
    end

    def call(message, conversation_history = [])
      messages = conversation_history.last(6) + [{ role: "user", content: message }]

      response = @claude.messages(
        messages: messages,
        system: SYSTEM_PROMPT,
        **@budget.budget_for(:intent_analyzer)
      )

      @budget.track!(response)
      parse_intent(response, message)
    end

    private

    def parse_intent(response, raw_message)
      text = response.dig("content", 0, "text") || "{}"
      parsed = extract_json(text)
      data = parsed.is_a?(Hash) ? parsed : {}

      ParsedIntent.new(
        commander: data["commander"],
        bracket: data["bracket"]&.to_i,
        play_styles: Array(data["play_styles"]),
        constraints: (data["constraints"] || {}).with_indifferent_access,
        raw_message: raw_message
      )
    rescue JSON::ParserError => e
      Rails.logger.warn "IntentAnalyzer: JSON parse failed: #{e.message}"
      ParsedIntent.new(
        commander: nil, bracket: 2, play_styles: [], constraints: {}.with_indifferent_access,
        raw_message: raw_message
      )
    end
  end
end
