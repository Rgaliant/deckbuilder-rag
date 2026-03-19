class ChatMessageBlueprint < Blueprinter::Base
  identifier :id
  fields :role, :content, :created_at

  field :tokens_used do |msg|
    msg.metadata&.dig("tokens_used")
  end

  field :latency_ms do |msg|
    msg.metadata&.dig("latency_ms")
  end
end
