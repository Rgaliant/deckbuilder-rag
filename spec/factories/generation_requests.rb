FactoryBot.define do
  factory :generation_request do
    sequence(:idempotency_key) { |n| "test-key-#{n}" }
    status { "pending" }
    request_params { { commander: "Aesi, Tyrant of Gyre Strait", bracket: 2 } }
  end
end
