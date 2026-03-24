module Api
  module V1
    class MetricsController < ApplicationController
      def summary
        since = 24.hours.ago

        events = MetricEvent.where(created_at: since..)
        chat_events = events.where(event_type: "chat_request").where("metadata->>'snapshot' IS NULL")

        total_requests = chat_events.count
        cache_hits = chat_events.where(cache_hit: true).count

        render json: {
          latency: Metrics::PercentileStore.percentiles,
          tokens: {
            total_input: chat_events.sum(:tokens_input),
            total_output: chat_events.sum(:tokens_output),
            total_cost_usd: chat_events.sum(:cost_usd)&.round(4)
          },
          cache: {
            hit_rate: total_requests > 0 ? (cache_hits.to_f / total_requests).round(3) : 0
          },
          rag: {
            avg_top_score: events.where(event_type: "rag_retrieval").average(:rag_score)&.round(4)
          },
          hallucinations: {
            total_count: events.where(event_type: "hallucination_detected")
                               .sum("(metadata->>'count')::int"),
            rate_per_request: total_requests > 0 ?
              (events.where(event_type: "hallucination_detected").count.to_f / total_requests).round(4) : 0
          },
          jobs: {
            deck_generation_queue_depth: SolidQueue::Job.where(queue_name: "deck_generation", finished_at: nil).count
          },
          circuit_breakers: {
            claude_api: CIRCUIT_CLAUDE.open? ? "OPEN" : "CLOSED",
            scryfall_api: CIRCUIT_SCRYFALL.open? ? "OPEN" : "CLOSED"
          }
        }
      rescue => e
        render json: { error: e.message }, status: :internal_server_error
      end
    end
  end
end
