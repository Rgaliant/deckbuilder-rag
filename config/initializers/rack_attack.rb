class Rack::Attack
  # Use Redis store if available, fallback to memory
  begin
    cache.store = ActiveSupport::Cache::RedisCacheStore.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0"))
  rescue => e
    Rails.logger.warn "Rack::Attack: falling back to memory store (#{e.message})"
  end

  # 60 requests/min per IP (general)
  throttle("ip/general", limit: ENV.fetch("RATE_LIMIT_IP_PER_MIN", 60).to_i, period: 1.minute) do |req|
    req.ip
  end

  # 10 requests/min per session for chat
  throttle("session/chat", limit: ENV.fetch("RATE_LIMIT_CHAT_PER_MIN", 10).to_i, period: 1.minute) do |req|
    if req.path.include?("/chat_sessions") && req.post?
      req.env["HTTP_X_SESSION_ID"] || req.ip
    end
  end

  # 5 requests/hour per IP for deck generation
  throttle("ip/deck_gen", limit: ENV.fetch("RATE_LIMIT_DECK_GEN_PER_HOUR", 5).to_i, period: 1.hour) do |req|
    if req.path.include?("/decks/generate") && req.post?
      req.ip
    end
  end

  # Custom response for throttled requests
  self.throttled_responder = lambda do |req|
    env = req.respond_to?(:env) ? req.env : req
    retry_after = (env["rack.attack.match_data"] || {})[:period]
    [
      429,
      {
        "Content-Type" => "application/json",
        "Retry-After" => retry_after.to_s
      },
      [{ error: "Too many requests", retry_after: retry_after }.to_json]
    ]
  end
end
