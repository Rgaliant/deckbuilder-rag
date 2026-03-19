class GenerationRequestBlueprint < Blueprinter::Base
  identifier :id
  fields :idempotency_key, :status, :error_message, :started_at, :completed_at

  field :poll_url do |gr|
    gr.poll_url
  end

  field :deck_id do |gr|
    gr.deck_id
  end
end
