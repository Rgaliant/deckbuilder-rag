require "rails_helper"

RSpec.describe Mtg::ColorIdentityValidator do
  let(:validator) { described_class.new(["G", "U"]) }

  describe "#valid_for_deck?" do
    it "accepts cards with subset identity" do
      expect(validator.valid_for_deck?(["G"])).to be true
      expect(validator.valid_for_deck?(["U"])).to be true
      expect(validator.valid_for_deck?(["G", "U"])).to be true
      expect(validator.valid_for_deck?([])).to be true
    end

    it "rejects cards outside commander identity" do
      expect(validator.valid_for_deck?(["R"])).to be false
      expect(validator.valid_for_deck?(["G", "R"])).to be false
    end

    it "accepts colorless (C) cards" do
      expect(validator.valid_for_deck?(["C"])).to be true
    end
  end
end
