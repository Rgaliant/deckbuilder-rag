class Deck < ApplicationRecord
  BRACKETS = (1..4).to_a
  STATUSES = %w[draft building complete].freeze

  has_many :deck_cards, dependent: :destroy
  has_many :cards, through: :deck_cards
  has_one :generation_request, dependent: :nullify

  validates :name, presence: true
  validates :bracket, inclusion: { in: BRACKETS }
  validates :status, inclusion: { in: STATUSES }

  scope :by_bracket, ->(n) { where(bracket: n) }
  scope :complete, -> { where(status: "complete") }

  def commander
    deck_cards.find_by(is_commander: true)&.card
  end

  def card_count
    deck_cards.sum(:quantity)
  end

  def valid_deck?
    card_count == 100 && deck_cards.where(is_commander: true).count == 1
  end
end
