class GenerationRequest < ApplicationRecord
  belongs_to :deck, optional: true

  STATUSES = %w[pending processing completed failed].freeze
  validates :idempotency_key, presence: true, uniqueness: true
  validates :status, inclusion: { in: STATUSES }

  scope :pending, -> { where(status: "pending") }
  scope :processing, -> { where(status: "processing") }
  scope :completed, -> { where(status: "completed") }
  scope :failed, -> { where(status: "failed") }

  def start_processing!(job_id)
    update!(status: "processing", started_at: Time.current, job_id: job_id)
  end

  def complete!(deck, result_data = {})
    update!(
      status: "completed",
      deck: deck,
      result: result_data,
      completed_at: Time.current
    )
  end

  def fail!(message)
    update!(
      status: "failed",
      error_message: message,
      completed_at: Time.current
    )
  end

  def poll_url
    "/api/v1/generation_requests/#{idempotency_key}"
  end

  def terminal?
    status.in?(%w[completed failed])
  end
end
