class ChatSession < ApplicationRecord
  self.implicit_order_column = "created_at"

  has_many :chat_messages, dependent: :destroy

  STATUSES = %w[active archived].freeze
  validates :status, inclusion: { in: STATUSES }

  before_create :set_last_activity

  def touch_activity!
    update!(last_activity_at: Time.current)
  end

  def conversation_history
    chat_messages.order(:created_at).map do |msg|
      { role: msg.role, content: msg.content }
    end
  end

  private

  def set_last_activity
    self.last_activity_at ||= Time.current
  end
end
