class CardBlueprint < Blueprinter::Base
  identifier :id

  fields :scryfall_id, :name, :mana_cost, :cmc, :type_line, :oracle_text,
         :colors, :color_identity, :keywords, :rarity, :layout

  field :image_url do |card|
    card.image_uris&.dig("normal") || card.image_uris&.dig("large")
  end

  field :price_usd do |card|
    card.prices&.dig("usd")
  end

  view :minimal do
    fields :id, :scryfall_id, :name, :mana_cost, :type_line, :color_identity, :rarity
    field :image_url do |card|
      card.image_uris&.dig("normal")
    end
    field :price_usd do |card|
      card.prices&.dig("usd")
    end
    field :scryfall_uri do |card|
      "https://scryfall.com/card/#{card.scryfall_id}"
    end
  end
end
