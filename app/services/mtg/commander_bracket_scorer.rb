module Mtg
  # Estimates Commander bracket (1-4) based on card characteristics
  # Bracket definitions (Commander Rules Committee):
  # 1 = Exhibition (precons, no tutors/extra turns/etc)
  # 2 = Core (good cards, no tutors/stax/etc)
  # 3 = Upgraded (tutors ok, some combos)
  # 4 = Optimized (CEDH-adjacent: fast mana, best tutors, consistent combos)
  class CommanderBracketScorer
    BRACKET_4_KEYWORDS = %w[
      demonic tutor vampiric tutor imperial seal mystical tutor
      sol ring mana crypt mana vault lotus petal
      thassa's oracle thoracle consultation thoracle flash hulk
      dockside extortionist
    ].freeze

    BRACKET_3_KEYWORDS = %w[
      tutor search library combo infinite
      counterspell cyclonic rift rhystic study
    ].freeze

    STAX_KEYWORDS = %w[
      winter orb stasis static orb trinisphere sphere of resistance
    ].freeze

    def self.score(card_names)
      new(card_names).score
    end

    def initialize(card_names)
      @names = card_names.map(&:downcase)
    end

    def score
      return 4 if contains_any?(BRACKET_4_KEYWORDS)
      return 4 if contains_any?(STAX_KEYWORDS)
      return 3 if contains_any?(BRACKET_3_KEYWORDS)
      2
    end

    private

    def contains_any?(keywords)
      keywords.any? { |kw| @names.any? { |n| n.include?(kw) } }
    end
  end
end
