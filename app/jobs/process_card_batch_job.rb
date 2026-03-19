class ProcessCardBatchJob < ApplicationJob
  queue_as :ingest

  EMBED_BATCH_SIZE = 100

  def perform(raw_cards)
    Rails.logger.info "ProcessCardBatchJob: Upserting #{raw_cards.size} cards"

    scryfall_ids = raw_cards.map { |c| c["id"] }
    existing = Card.where(scryfall_id: scryfall_ids).index_by(&:scryfall_id)

    cards_to_embed = []

    ActiveRecord::Base.transaction do
      raw_cards.each do |raw|
        attrs = Scryfall::CardTransformer.transform(raw)
        card = existing[attrs[:scryfall_id]] || Card.new

        if card.new_record? || card.updated_at < 24.hours.ago
          card.assign_attributes(attrs)
          card.embedding_text = Embedding::CardTextBuilder.build(card)
          # Clear indexed_at so reindex picks it up
          card.indexed_at = nil if card.embedding_text_changed?
          card.save!
          cards_to_embed << card.id
        end
      end
    end

    Rails.logger.info "ProcessCardBatchJob: Saved. Queuing #{cards_to_embed.size} for embedding."

    cards_to_embed.each_slice(EMBED_BATCH_SIZE) do |ids|
      EmbedCardBatchJob.perform_later(ids)
    end
  rescue => e
    Rails.logger.error "ProcessCardBatchJob failed: #{e.class} #{e.message}"
    raise
  end
end
