module Mtg
  # Filters a card list against a user's collection (future feature: decklist import)
  # Currently returns all cards as "in collection"
  class CollectionFilter
    def initialize(collection_card_ids = [])
      @collection_ids = Set.new(collection_card_ids)
    end

    def filter(cards)
      return cards if @collection_ids.empty?
      cards.select { |c| @collection_ids.include?(c.scryfall_id) }
    end

    def in_collection?(card)
      @collection_ids.empty? || @collection_ids.include?(card.scryfall_id)
    end
  end
end
