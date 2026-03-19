require "sidekiq/web"

Rails.application.routes.draw do
  Sidekiq::Web.use ActionDispatch::Cookies
  Sidekiq::Web.use ActionDispatch::Session::CookieStore, key: "_sidekiq_session"
  mount Sidekiq::Web => "/sidekiq"

  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"

  namespace :api do
    namespace :v1 do
      # Chat
      resources :chat_sessions, only: [:create] do
        resources :messages, only: [:create, :index], controller: "chat_messages"
      end

      # Decks
      post "decks/generate", to: "deck_generation#create"
      resources :decks, only: [:show, :update]

      # Generation requests (polling)
      resources :generation_requests, only: [:show], param: :key

      # Cards
      resources :cards, only: [] do
        collection do
          get :search
        end
      end

      # Health + observability
      get "health", to: "health#show"
      get "health/deep", to: "health#deep"
      get "metrics/summary", to: "metrics#summary"
    end
  end
end
