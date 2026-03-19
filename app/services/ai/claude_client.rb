module Ai
  class ClaudeClient
    ANTHROPIC_API_URL = "https://api.anthropic.com"
    DEFAULT_MODEL = "claude-sonnet-4-6"
    API_VERSION = "2023-06-01"

    RateLimitError = Class.new(StandardError)
    ApiError = Class.new(StandardError)

    def initialize(api_key: nil)
      @api_key = api_key || ENV["ANTHROPIC_API_KEY"]
      raise ApiError, "No Anthropic API key provided" if @api_key.blank?

      @conn = Faraday.new(url: ANTHROPIC_API_URL) do |f|
        f.request :retry,
          max: 3,
          interval: 0.5,
          interval_randomness: 0.15,
          backoff_factor: 2,
          exceptions: [Faraday::TimeoutError, Faraday::ConnectionFailed]
        f.adapter Faraday.default_adapter
        f.options.timeout = 60
        f.options.open_timeout = 10
      end
    end

    def messages(messages:, system: nil, max_tokens: 4096, model: DEFAULT_MODEL, **opts)
      CIRCUIT_CLAUDE.run do
        body = {
          model: model,
          max_tokens: max_tokens,
          messages: messages
        }
        body[:system] = system if system.present?
        body.merge!(opts)

        response = @conn.post("/v1/messages") do |req|
          req.headers["x-api-key"] = @api_key
          req.headers["anthropic-version"] = API_VERSION
          req.headers["content-type"] = "application/json"
          req.body = body.to_json
        end

        handle_response(response)
      end
    rescue Circuitbox::OpenCircuitError => e
      raise ApiError, "Claude API circuit open: #{e.message}"
    end

    private

    def handle_response(response)
      case response.status
      when 200
        JSON.parse(response.body)
      when 429
        retry_after = response.headers["retry-after"]&.to_i || 60
        raise RateLimitError, "Rate limited. Retry after #{retry_after}s"
      when 400..499
        body = JSON.parse(response.body) rescue {}
        raise ApiError, "Claude API error #{response.status}: #{body['error']&.dig('message') || response.body}"
      when 500..599
        raise ApiError, "Claude API server error #{response.status}"
      end
    end
  end
end
