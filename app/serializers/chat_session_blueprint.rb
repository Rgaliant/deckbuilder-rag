class ChatSessionBlueprint < Blueprinter::Base
  identifier :id
  fields :status, :last_activity_at, :created_at
end
