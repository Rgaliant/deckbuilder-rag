FactoryBot.define do
  factory :card do
    sequence(:scryfall_id) { |n| "scryfall-#{n}-#{SecureRandom.hex(4)}" }
    name { Faker::Lorem.words(number: 2).map(&:capitalize).join(" ") }
    mana_cost { "{2}{G}" }
    cmc { 3.0 }
    type_line { "Creature — Elf" }
    oracle_text { "When this creature enters, draw a card." }
    colors { ["G"] }
    color_identity { ["G"] }
    keywords { [] }
    legalities { { "commander" => "legal" } }
    rarity { "uncommon" }
    prices { { "usd" => "1.50" } }
    image_uris { { "normal" => "https://example.com/card.jpg" } }
    layout { "normal" }
    embedding_text { "Card: #{name}. Type: #{type_line}." }

    trait :legendary_creature do
      type_line { "Legendary Creature — Merfolk" }
      name { "Aesi, Tyrant of Gyre Strait" }
      color_identity { ["G", "U"] }
      colors { ["G", "U"] }
      mana_cost { "{4}{G}{U}" }
      cmc { 6.0 }
    end

    trait :with_embedding do
      after(:create) do |card|
        card.update!(
          embedding: Array.new(384) { rand(-1.0..1.0) },
          indexed_at: Time.current
        )
      end
    end
  end
end
