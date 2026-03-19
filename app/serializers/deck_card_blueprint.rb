class DeckCardBlueprint < Blueprinter::Base
  identifier :id
  fields :quantity, :is_commander, :category, :notes

  association :card, blueprint: CardBlueprint, view: :minimal
end
