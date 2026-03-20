Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins(
      "http://localhost:5173",                             # local Vite dev server
      "https://tribal-radar-490716-k5-6707e.web.app",     # Firebase Hosting
      "https://tribal-radar-490716-k5-6707e.firebaseapp.com"
    )

    resource "*",
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      credentials: false
  end
end
