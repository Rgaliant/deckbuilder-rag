module Scryfall
  class CardSearchClient
    BASE_URL = "https://api.scryfall.com"

    def initialize
      @conn = Faraday.new(url: BASE_URL) do |f|
        f.adapter Faraday.default_adapter
        f.headers["User-Agent"] = "DeckbuilderRAG/1.0"
        f.options.timeout = 10
      end
    end

    def search(query, colors: nil, type: nil, cmc_max: nil)
      q = build_query(query, colors: colors, type: type, cmc_max: cmc_max)
      CIRCUIT_SCRYFALL.run do
        response = @conn.get("/cards/search", q: q, format: "json")
        return [] if response.status == 404
        JSON.parse(response.body)["data"] || []
      end
    rescue Circuitbox::OpenCircuitError
      []
    end

    private

    def build_query(query, colors: nil, type: nil, cmc_max: nil)
      parts = [query]
      parts << "id:#{colors.join('')}" if colors.present?
      parts << "t:#{type}" if type.present?
      parts << "cmc<=#{cmc_max}" if cmc_max.present?
      parts << "legal:commander"
      parts.compact.join(" ")
    end
  end
end
