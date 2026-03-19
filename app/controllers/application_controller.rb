class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
  rescue_from BackpressureGuard::BackpressureError, with: :service_unavailable
  rescue_from Ai::ClaudeClient::ApiError, with: :bad_gateway

  private

  def not_found(e)
    render json: { error: e.message }, status: :not_found
  end

  def unprocessable_entity(e)
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def service_unavailable(e)
    render json: { error: e.message }, status: :service_unavailable
  end

  def bad_gateway(e)
    render json: { error: "Upstream AI service error: #{e.message}" }, status: :bad_gateway
  end
end
