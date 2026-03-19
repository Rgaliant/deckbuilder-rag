require "rails_helper"

RSpec.describe GenerationRequest, type: :model do
  describe "validations" do
    subject { build(:generation_request) }
    it { should validate_presence_of(:idempotency_key) }
    it { should validate_uniqueness_of(:idempotency_key) }
  end

  describe "#start_processing!" do
    it "updates status and timestamps" do
      req = create(:generation_request)
      req.start_processing!("job-123")
      expect(req.status).to eq("processing")
      expect(req.job_id).to eq("job-123")
      expect(req.started_at).to be_present
    end
  end

  describe "#complete!" do
    it "marks as completed with deck" do
      req = create(:generation_request)
      deck = create(:deck)
      req.complete!(deck, { card_count: 100 })
      expect(req.status).to eq("completed")
      expect(req.deck).to eq(deck)
      expect(req.completed_at).to be_present
    end
  end

  describe "#fail!" do
    it "marks as failed with error message" do
      req = create(:generation_request)
      req.fail!("API error")
      expect(req.status).to eq("failed")
      expect(req.error_message).to eq("API error")
    end
  end

  describe "#terminal?" do
    it "returns true for completed and failed" do
      expect(build(:generation_request, status: "completed").terminal?).to be true
      expect(build(:generation_request, status: "failed").terminal?).to be true
      expect(build(:generation_request, status: "pending").terminal?).to be false
    end
  end
end
