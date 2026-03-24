class BackpressureGuard
  QUEUE_LIMITS = {
    deck_generation: ENV.fetch("DECK_GENERATION_QUEUE_MAX", 50).to_i
  }.freeze

  BackpressureError = Class.new(StandardError)

  def self.check!(queue_name)
    limit = QUEUE_LIMITS[queue_name.to_sym]
    return unless limit

    current = SolidQueue::Job.where(queue_name: queue_name.to_s, finished_at: nil).count
    if current >= limit
      raise BackpressureError,
        "Queue '#{queue_name}' is at capacity (#{current}/#{limit}). Please try again later."
    end
  end
end
