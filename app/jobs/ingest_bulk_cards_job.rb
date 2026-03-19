class IngestBulkCardsJob < ApplicationJob
  queue_as :ingest

  BATCH_SIZE = 500

  def perform
    Rails.logger.info "IngestBulkCardsJob: Downloading Scryfall bulk data"

    dest_path = Scryfall::BulkDownloadClient.new.download_oracle_cards

    Rails.logger.info "IngestBulkCardsJob: Parsing and enqueuing batches"

    batch = []
    count = 0

    File.foreach(dest_path) do |line|
      line = line.strip.chomp(",").chomp
      next if line == "[" || line == "]" || line.empty?

      begin
        card_data = JSON.parse(line)
        next unless card_data["object"] == "card"
        next unless card_data.dig("legalities", "commander") == "legal"

        batch << card_data

        if batch.size >= BATCH_SIZE
          ProcessCardBatchJob.perform_later(batch)
          count += batch.size
          Rails.logger.info "IngestBulkCardsJob: Enqueued batch, total so far: #{count}"
          batch = []
        end
      rescue JSON::ParserError
        next
      end
    end

    # Process remaining
    ProcessCardBatchJob.perform_later(batch) if batch.any?
    count += batch.size

    Rails.logger.info "IngestBulkCardsJob: Done. #{count} cards queued."
    File.delete(dest_path) rescue nil
  end
end
