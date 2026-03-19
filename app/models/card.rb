class Card < ApplicationRecord
  has_neighbors :embedding

  has_many :deck_cards, dependent: :destroy
  has_many :decks, through: :deck_cards

  validates :scryfall_id, presence: true, uniqueness: true
  validates :name, presence: true

  scope :with_embedding, -> { where.not(embedding: nil) }
  scope :needing_embedding, -> { where(indexed_at: nil).or(where(indexed_at: ..7.days.ago)) }
  scope :legal_in_commander, -> { where("legalities->>'commander' = 'legal'") }

  # Color identity filter: card's identity must be subset of commander's identity
  scope :within_color_identity, ->(colors) {
    where("color_identity <@ ARRAY[?]::varchar[]", colors)
  }

  # Full-text search
  scope :search_name, ->(query) {
    where("to_tsvector('english', name) @@ plainto_tsquery('english', ?)", query)
  }

  def commander?
    type_line&.include?("Legendary") && (type_line&.include?("Creature") || oracle_text&.include?("can be your commander"))
  end

  def embedding_stale?
    indexed_at.nil? || indexed_at < 7.days.ago
  end
end
