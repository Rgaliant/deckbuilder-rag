module Scryfall
  class CardTransformer
    # Transforms a raw Scryfall card hash into Card model attributes
    def self.transform(raw)
      new(raw).transform
    end

    def initialize(raw)
      @raw = raw
    end

    def transform
      {
        scryfall_id: @raw["id"],
        name: @raw["name"],
        mana_cost: @raw["mana_cost"],
        cmc: @raw["cmc"]&.to_f,
        type_line: @raw["type_line"],
        oracle_text: extract_oracle_text,
        colors: @raw["colors"] || [],
        color_identity: @raw["color_identity"] || [],
        keywords: @raw["keywords"] || [],
        legalities: @raw["legalities"] || {},
        rarity: @raw["rarity"],
        prices: @raw["prices"] || {},
        image_uris: extract_image_uris,
        layout: @raw["layout"]
      }
    end

    private

    def extract_oracle_text
      # Handle double-faced cards
      if @raw["card_faces"].present?
        @raw["card_faces"].map { |f| f["oracle_text"] }.compact.join(" // ")
      else
        @raw["oracle_text"]
      end
    end

    def extract_image_uris
      if @raw["image_uris"].present?
        @raw["image_uris"]
      elsif @raw["card_faces"]&.first&.dig("image_uris").present?
        @raw["card_faces"].first["image_uris"]
      else
        {}
      end
    end
  end
end
