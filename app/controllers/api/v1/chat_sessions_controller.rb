module Api
  module V1
    class ChatSessionsController < ApplicationController
      def create
        session = ChatSession.create!(status: "active")
        render json: ChatSessionBlueprint.render_as_hash(session), status: :created
      end
    end
  end
end
