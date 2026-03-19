class BackpressureGuard
  QUEUE_LIMITS = {
    deck_generation: ENV.fetch("DECK_GENERATION_QUEUE_MAX", 50).to_i
  }.freeze

  BackpressureError = Class.new(StandardError)

  def self.check!(queue_name)
    limit = QUEUE_LIMITS[queue_name.to_sym]
    return unless limit

    current = Sidekiq::Queue.new(queue_name.to_s).size
    if current >= limit
      raise BackpressureError,
        "Queue '#{queue_name}' is at capacity (#{current}/#{limit}). Please try again later."
    end
  end
end
