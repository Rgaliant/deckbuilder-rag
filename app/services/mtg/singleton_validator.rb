module Mtg
  class SingletonValidator
    BASIC_LANDS = %w[Plains Island Swamp Mountain Forest Snow-Covered\ Plains
                     Snow-Covered\ Island Snow-Covered\ Swamp Snow-Covered\ Mountain
                     Snow-Covered\ Forest Wastes].freeze

    def initialize(card_names)
      @names = card_names
    end

    def valid?
      violations.empty?
    end

    def violations
      @names
        .reject { |name| BASIC_LANDS.include?(name) }
        .group_by(&:itself)
        .select { |_, v| v.size > 1 }
        .keys
    end
  end
end
