class ChatMessage < ApplicationRecord
  belongs_to :chat_session

  ROLES = %w[user assistant system].freeze
  validates :role, inclusion: { in: ROLES }
  validates :content, presence: true

  scope :by_session, ->(id) { where(chat_session_id: id) }
  scope :conversation, -> { where(role: %w[user assistant]).order(:created_at) }
end
