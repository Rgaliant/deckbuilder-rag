module Api
  module V1
    class HealthController < ApplicationController
      def show
        render json: { status: "ok", time: Time.current }
      end

      def deep
        checks = {
          database: check_database,
          redis: check_redis,
          solid_queue: check_solid_queue,
          circuit_breakers: circuit_breaker_status,
          last_ingest: last_ingest_info,
          latency_percentiles: Metrics::PercentileStore.percentiles
        }

        overall = checks.values.all? { |v| v[:status] == "ok" } ? "ok" : "degraded"

        render json: { status: overall, checks: checks, time: Time.current },
               status: overall == "ok" ? :ok : :multi_status
      end

      private

      def check_database
        ActiveRecord::Base.connection.execute("SELECT 1")
        card_count = Card.count
        { status: "ok", card_count: card_count }
      rescue => e
        { status: "error", error: e.message }
      end

      def check_redis
        REDIS_POOL.with { |r| r.ping }
        { status: "ok" }
      rescue => e
        { status: "error", error: e.message }
      end

      def check_solid_queue
        queues = SolidQueue::Job.where(finished_at: nil)
                                .group(:queue_name)
                                .count
                                .map { |name, size| { name: name, size: size } }
        { status: "ok", queues: queues }
      rescue => e
        { status: "error", error: e.message }
      end

      def circuit_breaker_status
        {
          status: "ok",
          claude_api: CIRCUIT_CLAUDE.open? ? "OPEN" : "CLOSED",
          scryfall_api: CIRCUIT_SCRYFALL.open? ? "OPEN" : "CLOSED"
        }
      rescue => e
        { status: "error", error: e.message }
      end

      def last_ingest_info
        last = MetricEvent.by_type("embedding_batch").order(:created_at).last
        {
          status: "ok",
          last_ingest_at: last&.created_at,
          indexed_cards: Card.with_embedding.count
        }
      rescue => e
        { status: "error", error: e.message }
      end
    end
  end
end
