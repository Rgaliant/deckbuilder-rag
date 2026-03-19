module Ai
  class DeckValidator
    ValidationResult = Data.define(:valid, :errors, :warnings)

    def initialize(token_budget)
      @budget = token_budget
    end

    def call(built_deck, intent, candidate_cards)
      errors = []
      warnings = []

      id_map = candidate_cards.each_with_index.to_h { |card, i| [i + 1, card] }
      selected = built_deck.card_ids.map { |id| id_map[id] }.compact
      all_cards = [built_deck.commander, *selected].compact

      # 100-card rule
      total = all_cards.size
      errors << "Deck has #{total} cards, expected 100" unless total == 100

      # Commander check
      errors << "No commander selected" if built_deck.commander.nil?

      # Singleton rule (basic lands excluded)
      singleton = Mtg::SingletonValidator.new(all_cards.map(&:name))
      unless singleton.valid?
        errors << "Singleton violations: #{singleton.violations.join(', ')}"
      end

      # Color identity
      if built_deck.commander
        validator = Mtg::ColorIdentityValidator.new(built_deck.commander.color_identity)
        violations = selected.reject { |c| validator.valid_for_deck?(c.color_identity) }
        if violations.any?
          errors << "Color identity violations: #{violations.map(&:name).join(', ')}"
        end
      end

      # Bracket check
      bracket = intent.bracket || 2
      estimated_bracket = Mtg::CommanderBracketScorer.score(all_cards.map(&:name))
      if estimated_bracket > bracket
        warnings << "Deck estimated at bracket #{estimated_bracket}, target is #{bracket}"
      end

      # Hallucination warning
      if built_deck.hallucination_count > 0
        warnings << "#{built_deck.hallucination_count} cards were not in the retrieval set and were excluded"
      end

      ValidationResult.new(valid: errors.empty?, errors: errors, warnings: warnings)
    end
  end
end
