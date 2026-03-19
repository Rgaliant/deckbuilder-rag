class MetricEvent < ApplicationRecord
  self.record_timestamps = false

  EVENT_TYPES = %w[
    chat_request
    deck_generation
    embedding_batch
    ingest_batch
    rag_retrieval
    circuit_open
    rate_limit_hit
    hallucination_detected
  ].freeze

  validates :event_type, inclusion: { in: EVENT_TYPES }

  before_create -> { self.created_at = Time.current }

  scope :recent, ->(hours = 24) { where(created_at: hours.hours.ago..) }
  scope :by_type, ->(type) { where(event_type: type) }
  scope :cache_hits, -> { where(cache_hit: true) }

  def self.record(event_type:, **attrs)
    create!(event_type: event_type, **attrs)
  rescue => e
    Rails.logger.error "MetricEvent.record failed: #{e.message}"
  end
end
