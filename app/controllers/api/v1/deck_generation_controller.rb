module Api
  module V1
    class DeckGenerationController < ApplicationController
      def create
        idempotency_key = request.headers["X-Idempotency-Key"] ||
                          params[:idempotency_key] ||
                          SecureRandom.hex(16)

        BackpressureGuard.check!(:deck_generation)

        gen_request = GenerationRequest.find_or_initialize_by(idempotency_key: idempotency_key)

        if gen_request.persisted? && gen_request.terminal?
          return render json: GenerationRequestBlueprint.render_as_hash(gen_request), status: :ok
        end

        unless gen_request.persisted?
          gen_request.assign_attributes(
            status: "pending",
            request_params: deck_params.to_h
          )
          gen_request.save!
        end

        job = GenerateDeckJob.perform_later(gen_request.id)
        gen_request.update!(job_id: job.job_id) if job.respond_to?(:job_id)

        render json: {
          **GenerationRequestBlueprint.render_as_hash(gen_request),
          poll_url: gen_request.poll_url
        }, status: :accepted
      end

      private

      def deck_params
        params.permit(:commander, :bracket, play_styles: [])
      end
    end
  end
end
