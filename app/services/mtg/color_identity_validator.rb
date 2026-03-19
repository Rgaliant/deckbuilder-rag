module Mtg
  class ColorIdentityValidator
    COLORS = %w[W U B R G].freeze

    def initialize(commander_identity)
      @identity = Array(commander_identity).map(&:upcase)
    end

    # Returns true if card's color identity is subset of commander's
    def valid_for_deck?(card_identity)
      Array(card_identity).map(&:upcase).all? { |c| @identity.include?(c) || c == "C" }
    end

    def self.normalize(colors)
      Array(colors).map(&:upcase).select { |c| COLORS.include?(c) }.uniq.sort
    end
  end
end
