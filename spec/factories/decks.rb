FactoryBot.define do
  factory :deck do
    name { "Test Commander Deck" }
    commander_name { "Aesi, Tyrant of Gyre Strait" }
    bracket { 2 }
    color_identity { ["G", "U"] }
    play_styles { ["landfall"] }
    strategy_notes { "A landfall strategy deck." }
    status { "complete" }
  end
end
