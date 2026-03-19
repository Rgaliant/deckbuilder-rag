module Ai
  class DeckBuilder
    include JsonExtractor
    BuiltDeck = Data.define(:commander, :card_ids, :card_names, :categories, :hallucination_count)

    def initialize(claude_client, token_budget)
      @claude = claude_client
      @budget = token_budget
    end

    def call(intent, candidate_cards)
      return empty_deck if candidate_cards.empty?

      # Build numbered card list for injection (hallucination guard)
      card_list = candidate_cards.each_with_index.map do |card, i|
        "[#{i + 1}] #{card.name} | #{card.type_line} | #{card.mana_cost} | #{card.color_identity.join('')}"
      end.join("\n")

      system_prompt = build_system_prompt(intent, card_list)
      user_prompt = build_user_prompt(intent, candidate_cards.size)

      response = @claude.messages(
        messages: [{ role: "user", content: user_prompt }],
        system: system_prompt,
        **@budget.budget_for(:deck_builder)
      )
      @budget.track!(response)

      text = response.dig("content", 0, "text") || "{}"
      Rails.logger.debug "DeckBuilder raw response (first 500): #{text[0, 500]}"
      parse_deck_response(text, candidate_cards)
    end

    private

    def build_system_prompt(intent, card_list)
      <<~PROMPT
        You are an expert Magic: The Gathering Commander deck builder.

        Commander: #{intent.commander || "to be determined"}
        Target Bracket: #{intent.bracket || 2}
        Play Styles: #{intent.play_styles.join(', ')}

        AVAILABLE CARDS (select ONLY from this numbered list by their [ID]):
        #{card_list}

        IMPORTANT RULES:
        - Select exactly 99 cards (commander is card 1 if present in list, otherwise note it)
        - Only reference cards by their [ID] numbers from the list above
        - Include: ~38 lands, ~10 ramp, ~10 card draw, ~10 removal/interaction, rest are synergy/threats
        - Ensure color identity compliance
        - Respond with valid JSON only

        JSON Schema:
        {
          "commander_id": number,
          "selected_ids": [number, ...],  // 99 non-commander cards
          "categories": { "land": [ids], "ramp": [ids], "card_draw": [ids], "removal": [ids], "interaction": [ids], "threat": [ids], "utility": [ids] }
        }
      PROMPT
    end

    def build_user_prompt(intent, available_count)
      "Build a #{intent.bracket || 2}-bracket Commander deck#{intent.commander ? " for #{intent.commander}" : ""}. " \
      "Focus on #{intent.play_styles.join(' and ')} strategy. " \
      "#{available_count} cards are available. Select 99 cards plus commander."
    end

    def parse_deck_response(text, candidates)
      parsed = extract_json(text)
      data = parsed.is_a?(Hash) ? parsed : {}
      id_map = candidates.each_with_index.to_h { |card, i| [i + 1, card] }

      commander_card = id_map[data["commander_id"]&.to_i]
      selected_ids = Array(data["selected_ids"]).map(&:to_i)

      # Hallucination guard: only allow IDs that exist in our candidate set
      valid_ids = selected_ids.select { |id| id_map.key?(id) }
      hallucination_count = selected_ids.size - valid_ids.size

      Rails.logger.debug "DeckBuilder: commander_id=#{data["commander_id"]}, selected_ids count=#{selected_ids.size}, valid_ids count=#{valid_ids.size}"
      if hallucination_count > 0
        Rails.logger.warn "DeckBuilder: #{hallucination_count} hallucinated card IDs detected"
        MetricEvent.record(event_type: "hallucination_detected", metadata: { count: hallucination_count })
      end

      selected_cards = valid_ids.map { |id| id_map[id] }
      categories = (data["categories"] || {}).transform_values do |ids|
        Array(ids).select { |id| id_map.key?(id.to_i) }.map { |id| id_map[id.to_i]&.name }.compact
      end

      # Pad to 99 if Claude returned fewer valid cards (after hallucination filtering)
      if selected_cards.size < 99
        used_ids = Set.new(valid_ids)
        used_ids << data["commander_id"]&.to_i
        padding = candidates.reject { |c| used_ids.include?(id_map.key(c)) }
          .first(99 - selected_cards.size)
        if padding.any?
          Rails.logger.info "DeckBuilder: padding #{padding.size} cards to reach 99"
          padding_ids = padding.map { |c| id_map.key(c) }
          valid_ids += padding_ids
          selected_cards += padding
          categories["utility"] = (categories["utility"] || []) + padding.map(&:name)
        end
      end

      BuiltDeck.new(
        commander: commander_card,
        card_ids: valid_ids,
        card_names: selected_cards.map(&:name),
        categories: categories,
        hallucination_count: hallucination_count
      )
    rescue JSON::ParserError => e
      Rails.logger.error "DeckBuilder: JSON parse failed: #{e.message}"
      empty_deck
    end

    def empty_deck
      BuiltDeck.new(commander: nil, card_ids: [], card_names: [], categories: {}, hallucination_count: 0)
    end
  end
end
