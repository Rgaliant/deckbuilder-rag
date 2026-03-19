class MetricsFlushJob < ApplicationJob
  queue_as :metrics

  def perform
    # Record p50/p95/p99 snapshots to MetricEvent for historical trending
    percs = Metrics::PercentileStore.percentiles(days: 1)

    MetricEvent.record(
      event_type: "chat_request",  # use existing type for snapshot
      metadata: {
        snapshot: true,
        p50_ms: percs[:p50],
        p95_ms: percs[:p95],
        p99_ms: percs[:p99]
      }
    )
  rescue => e
    Rails.logger.warn "MetricsFlushJob: #{e.message}"
  end
end
