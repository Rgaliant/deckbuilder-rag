module Scryfall
  class BulkDownloadClient
    BULK_DATA_URL = "https://api.scryfall.com/bulk-data"
    ORACLE_CARDS_TYPE = "oracle_cards"

    def initialize
      @conn = Faraday.new do |f|
        f.adapter Faraday.default_adapter
        f.headers["User-Agent"] = "DeckbuilderRAG/1.0"
        f.options.timeout = 300
        f.options.open_timeout = 30
      end
    end

    # Returns local path to downloaded JSON file
    def download_oracle_cards(dest_path = nil)
      dest_path ||= Rails.root.join("tmp", "oracle_cards.json")

      bulk_info = fetch_bulk_info
      download_url = bulk_info["download_uri"]
      size = bulk_info["size"]

      Rails.logger.info "Downloading oracle_cards bulk data (~#{(size.to_f / 1_048_576).round(1)} MB)"

      CIRCUIT_SCRYFALL.run do
        response = @conn.get(download_url)
        File.binwrite(dest_path, response.body)
      end

      dest_path
    end

    private

    def fetch_bulk_info
      CIRCUIT_SCRYFALL.run do
        response = @conn.get(BULK_DATA_URL)
        data = JSON.parse(response.body)
        data["data"].find { |d| d["type"] == ORACLE_CARDS_TYPE } ||
          raise("oracle_cards bulk data not found in Scryfall response")
      end
    end
  end
end
