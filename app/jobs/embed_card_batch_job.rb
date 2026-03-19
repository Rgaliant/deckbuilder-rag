class EmbedCardBatchJob < ApplicationJob
  queue_as :embed

  def perform(card_ids)
    Rails.logger.info "EmbedCardBatchJob: Embedding #{card_ids.size} cards"

    cards = Card.where(id: card_ids).to_a
    return if cards.empty?

    encoder = Embedding::SentenceTransformer.instance
    texts = cards.map { |c| c.embedding_text.presence || Embedding::CardTextBuilder.build(c) }
    embeddings = encoder.encode_batch(texts)

    now = Time.current

    Card.transaction do
      cards.zip(embeddings).each do |card, embedding|
        card.update_columns(
          embedding: "[#{embedding.join(',')}]",
          indexed_at: now
        )
      end
    end

    MetricEvent.record(
      event_type: "embedding_batch",
      metadata: { card_count: cards.size }
    )

    Rails.logger.info "EmbedCardBatchJob: Done. #{cards.size} cards embedded."
  rescue => e
    Rails.logger.error "EmbedCardBatchJob failed: #{e.class} #{e.message}"
    raise
  end
end
