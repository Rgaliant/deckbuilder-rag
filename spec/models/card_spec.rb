require "rails_helper"

RSpec.describe Card, type: :model do
  describe "validations" do
    subject { build(:card) }

    it { should validate_presence_of(:scryfall_id) }
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:scryfall_id) }
  end

  describe "scopes" do
    let!(:legal_card) { create(:card, legalities: { "commander" => "legal" }) }
    let!(:illegal_card) { create(:card, legalities: { "commander" => "banned" }) }

    describe ".legal_in_commander" do
      it "returns only legal cards" do
        expect(Card.legal_in_commander).to include(legal_card)
        expect(Card.legal_in_commander).not_to include(illegal_card)
      end
    end

    describe ".within_color_identity" do
      let!(:green_card) { create(:card, color_identity: ["G"]) }
      let!(:blue_green_card) { create(:card, color_identity: ["G", "U"]) }
      let!(:red_card) { create(:card, color_identity: ["R"]) }

      it "returns cards whose identity is a subset of the given colors" do
        results = Card.within_color_identity(["G", "U"])
        expect(results).to include(green_card, blue_green_card)
        expect(results).not_to include(red_card)
      end
    end
  end

  describe "#commander?" do
    it "returns true for legendary creatures" do
      card = build(:card, :legendary_creature)
      expect(card.commander?).to be true
    end

    it "returns false for non-legendary cards" do
      card = build(:card)
      expect(card.commander?).to be false
    end
  end

  describe "#embedding_stale?" do
    it "returns true when indexed_at is nil" do
      card = build(:card, indexed_at: nil)
      expect(card.embedding_stale?).to be true
    end

    it "returns false when recently indexed" do
      card = build(:card, indexed_at: 1.hour.ago)
      expect(card.embedding_stale?).to be false
    end
  end
end
