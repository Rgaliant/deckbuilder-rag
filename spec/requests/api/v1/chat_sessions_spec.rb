require "rails_helper"

RSpec.describe "Api::V1::ChatSessions", type: :request do
  describe "POST /api/v1/chat_sessions" do
    it "creates a new session" do
      post "/api/v1/chat_sessions"
      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["id"]).to be_present
      expect(json["status"]).to eq("active")
    end
  end
end
