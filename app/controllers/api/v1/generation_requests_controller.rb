module Api
  module V1
    class GenerationRequestsController < ApplicationController
      def show
        gen_request = GenerationRequest.find_by!(idempotency_key: params[:key])

        status_code = case gen_request.status
                      when "completed" then :ok
                      when "failed" then :unprocessable_entity
                      else :accepted
                      end

        render json: GenerationRequestBlueprint.render_as_hash(gen_request), status: status_code
      end
    end
  end
end
