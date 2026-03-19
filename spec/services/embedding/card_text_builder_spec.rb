require "rails_helper"

RSpec.describe Embedding::CardTextBuilder do
  describe ".build" do
    it "builds a text string from card attributes" do
      card = build(:card,
        name: "Cultivate",
        type_line: "Sorcery",
        oracle_text: "Search your library for up to two basic land cards",
        color_identity: ["G"],
        keywords: []
      )
      text = described_class.build(card)
      expect(text).to include("Cultivate")
      expect(text).to include("Sorcery")
      expect(text).to include("ramp")
    end

    it "categorizes removal spells" do
      card = build(:card,
        oracle_text: "Destroy target creature.",
        type_line: "Instant"
      )
      text = described_class.build(card)
      expect(text).to include("removal")
    end
  end
end
