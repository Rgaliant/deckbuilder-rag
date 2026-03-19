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

  desc "Ingest and embed all cards synchronously (no background jobs)"
  task sync: :environment do
    puts "Starting synchronous MTG card ingestion..."
    puts "This runs everything inline — no Solid Queue needed."
    puts ""

    dest_path = Scryfall::BulkDownloadClient.new.download_oracle_cards
    puts "Downloaded bulk data to #{dest_path}"

    batch = []
    card_count = 0
    batch_num = 0

    process_batch = lambda do |raw_cards|
      batch_num += 1
      puts "Batch #{batch_num}: upserting #{raw_cards.size} cards..."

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
            card.indexed_at = nil if card.embedding_text_changed?
            card.save!
            cards_to_embed << card.id
          end
        end
      end

      puts "  Saved. Embedding #{cards_to_embed.size} cards..."
      encoder = Embedding::SentenceTransformer.instance

      cards_to_embed.each_slice(100) do |ids|
        cards = Card.where(id: ids).to_a
        texts = cards.map { |c| c.embedding_text.presence || Embedding::CardTextBuilder.build(c) }
        embeddings = encoder.encode_batch(texts)
        now = Time.current
        Card.transaction do
          cards.zip(embeddings).each do |card, embedding|
            card.update_columns(embedding: "[#{embedding.join(',')}]", indexed_at: now)
          end
        end
        puts "    Embedded #{ids.size} cards."
      end
    end

    File.foreach(dest_path) do |line|
      line = line.strip.chomp(",").chomp
      next if line == "[" || line == "]" || line.empty?
      begin
        card_data = JSON.parse(line)
        next unless card_data["object"] == "card"
        next unless card_data.dig("legalities", "commander") == "legal"
        batch << card_data
        if batch.size >= 500
          process_batch.call(batch)
          card_count += batch.size
          batch = []
        end
      rescue JSON::ParserError
        next
      end
    end

    process_batch.call(batch) if batch.any?
    card_count += batch.size
    File.delete(dest_path) rescue nil

    puts ""
    puts "Done! #{card_count} cards ingested and embedded."
    puts "Total in DB: #{Card.count} | With embedding: #{Card.where.not(indexed_at: nil).count}"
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
