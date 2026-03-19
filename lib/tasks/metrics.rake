namespace :metrics do
  desc "Show metrics summary"
  task summary: :environment do
    since = 24.hours.ago
    events = MetricEvent.where(created_at: since..)
    chat_events = events.where(event_type: "chat_request").where("metadata->>'snapshot' IS NULL")

    percs = Metrics::PercentileStore.percentiles

    puts "=== Metrics (Last 24 hours) ==="
    puts "Requests:       #{chat_events.count}"
    puts "Latency p50:    #{percs[:p50]}ms"
    puts "Latency p95:    #{percs[:p95]}ms"
    puts "Latency p99:    #{percs[:p99]}ms"
    puts "Total tokens:   #{chat_events.sum(:tokens_input) + chat_events.sum(:tokens_output)}"
    puts "Total cost:     $#{chat_events.sum(:cost_usd)&.round(4)}"
    puts "Hallucinations: #{events.where(event_type: 'hallucination_detected').count}"
    puts "Circuit (claude): #{CIRCUIT_CLAUDE.open? ? 'OPEN' : 'CLOSED'}"
  end
end
