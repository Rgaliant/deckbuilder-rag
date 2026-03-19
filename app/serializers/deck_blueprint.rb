class DeckBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :commander_name, :bracket, :color_identity, :play_styles,
         :strategy_notes, :mulligan_guide, :status, :session_id

  field :card_count do |deck|
    deck.deck_cards.sum(:quantity)
  end

  view :with_cards do
    association :deck_cards, blueprint: DeckCardBlueprint
  end
end
