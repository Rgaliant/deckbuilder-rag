FactoryBot.define do
  factory :chat_session do
    status { "active" }
    context { {} }
    last_activity_at { Time.current }
  end
end
