class ReindexEmbeddingsJob < ApplicationJob
  queue_as :embed
  BATCH_SIZE = 100

  def perform
    stale = Card.needing_embedding

    count = stale.count
    Rails.logger.info "ReindexEmbeddingsJob: Found #{count} cards needing reindex"

    stale.in_batches(of: BATCH_SIZE) do |batch|
      EmbedCardBatchJob.perform_later(batch.pluck(:id))
    end

    Rails.logger.info "ReindexEmbeddingsJob: Enqueued #{(count / BATCH_SIZE.to_f).ceil} batches"
  end
end
