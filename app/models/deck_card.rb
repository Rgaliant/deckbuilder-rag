class DeckCard < ApplicationRecord
  belongs_to :deck
  belongs_to :card

  validates :quantity, numericality: { greater_than: 0 }

  CATEGORIES = %w[commander land ramp card_draw removal interaction threat finisher utility].freeze
end
