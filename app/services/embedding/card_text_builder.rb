module Embedding
  class CardTextBuilder
    # Builds a rich text representation of a card for embedding.
    # Designed to maximize semantic retrieval quality.
    def self.build(card)
      new(card).build
    end

    def initialize(card)
      @card = card
    end

    def build
      parts = []
      parts << "Card: #{@card.name}"
      parts << "Type: #{@card.type_line}" if @card.type_line.present?
      parts << "Mana cost: #{@card.mana_cost}" if @card.mana_cost.present?
      parts << "Color identity: #{@card.color_identity.join(', ')}" if @card.color_identity.present?
      parts << "Oracle text: #{@card.oracle_text}" if @card.oracle_text.present?
      parts << "Keywords: #{@card.keywords.join(', ')}" if @card.keywords.present?
      parts << "Rarity: #{@card.rarity}" if @card.rarity.present?

      # Categorize for improved semantic matching
      parts << categorize

      parts.join(". ")
    end

    private

    def categorize
      categories = []
      categories << "ramp" if ramp?
      categories << "card draw" if card_draw?
      categories << "removal" if removal?
      categories << "counterspell" if counterspell?
      categories << "tutor" if tutor?
      categories << "land" if land?
      categories << "board wipe" if board_wipe?
      "Category: #{categories.join(', ')}" if categories.any?
    end

    def oracle
      @card.oracle_text.to_s.downcase
    end

    def type
      @card.type_line.to_s.downcase
    end

    def ramp?
      oracle.match?(/add \{[wubrgc]\}|add.*mana|search.*basic land|additional land/) ||
        type.include?("mana")
    end

    def card_draw?
      oracle.match?(/draw \d+ card|draw a card|draw cards/)
    end

    def removal?
      oracle.match?(/destroy target|exile target|return target.*to (its owner|hand)|sacrifice/)
    end

    def counterspell?
      oracle.match?(/counter target spell|counter target (instant|sorcery|creature|artifact|enchantment|planeswalker)/)
    end

    def tutor?
      oracle.match?(/search your library.*creature|search your library.*card/)
    end

    def land?
      type.include?("land")
    end

    def board_wipe?
      oracle.match?(/destroy all|exile all creatures|all creatures.*die|each creature/)
    end
  end
end
