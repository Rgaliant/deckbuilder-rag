module Ai
  class CardRetriever
    DEFAULT_LIMIT = 150  # retrieve more than needed for LLM to select from

    def initialize(token_budget)
      @budget = token_budget
    end

    def call(intent)
      return [] unless intent.commander.present? || intent.play_styles.present?

      start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)

      query_text = build_query(intent)
      embedding = Embedding::SentenceTransformer.instance.encode(query_text)

      candidates = Card.nearest_neighbors(:embedding, embedding, distance: "cosine")
        .limit(DEFAULT_LIMIT * 3)

      # Post-filter: color identity
      if intent.commander.present?
        commander_card = Card.find_by("name ILIKE ?", intent.commander)
        if commander_card
          candidates = candidates.within_color_identity(commander_card.color_identity)
        end
      end

      # Exclude user-specified cards
      if intent.constraints[:exclude_cards].present?
        candidates = candidates.where.not(name: intent.constraints[:exclude_cards])
      end

      # Commander format legality
      candidates = candidates.legal_in_commander

      results = candidates.limit(DEFAULT_LIMIT).to_a

      latency = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time) * 1000).round

      log_rag_metrics(results, latency)

      results
    rescue => e
      Rails.logger.error "CardRetriever error: #{e.message}"
      []
    end

    private

    def build_query(intent)
      parts = []
      parts << "Commander deck for #{intent.commander}" if intent.commander.present?
      parts << "Play styles: #{intent.play_styles.join(', ')}" if intent.play_styles.present?
      parts.join(". ")
    end

    def log_rag_metrics(results, latency)
      MetricEvent.record(
        event_type: "rag_retrieval",
        duration_ms: latency,
        rag_score: results.first&.neighbor_distance,
        metadata: { result_count: results.size }
      )
    end
  end
end
