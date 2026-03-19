Circuitbox.configure do |config|
  config.default_circuit_store = Circuitbox::MemoryStore.new
end

CIRCUIT_CLAUDE = Circuitbox.circuit(
  :claude_api,
  exceptions: [Faraday::Error, Faraday::TimeoutError],
  time_window: 60,
  volume_threshold: 5,
  error_threshold: 50,
  sleep_window: 90,
  logger: Rails.logger
)

CIRCUIT_SCRYFALL = Circuitbox.circuit(
  :scryfall_api,
  exceptions: [Faraday::Error, Faraday::TimeoutError],
  time_window: 60,
  volume_threshold: 5,
  error_threshold: 50,
  sleep_window: 90,
  logger: Rails.logger
)
