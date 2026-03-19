namespace :mtg do
  desc "Ingest MTG cards from Scryfall bulk data into the database"
  task ingest: :environment do
    puts "Starting MTG card ingestion..."
    puts "This will download ~80MB of card data and may take 10-15 minutes."
    puts "Cards will be processed in batches and embedded in the background."
    puts ""

    IngestBulkCardsJob.perform_now

    puts ""
    puts "Ingestion job started. Cards are being processed in background jobs."
    puts "Run `bundle exec sidekiq` to process embedding jobs."
    puts "Check progress at GET /api/v1/health/deep"
  end

  desc "Re-embed all stale/null card embeddings"
  task reindex: :environment do
    puts "Starting embedding reindex..."
    ReindexEmbeddingsJob.perform_now
    puts "Reindex jobs enqueued."
  end

  desc "Show card statistics"
  task stats: :environment do
    puts "=== Card Database Stats ==="
    puts "Total cards:    #{Card.count}"
    puts "With embedding: #{Card.with_embedding.count}"
    puts "Needing embed:  #{Card.needing_embedding.count}"
    puts "Last indexed:   #{Card.where.not(indexed_at: nil).maximum(:indexed_at)}"
  end
end
