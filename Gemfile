source "https://rubygems.org"

ruby "3.3.0"

gem "rails", "~> 8.0.0"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "bootsnap", require: false

# Background jobs
gem "solid_queue"

# HTTP client
gem "faraday", "~> 2.14"
gem "faraday-retry", "~> 2.2"

# Rate limiting
gem "rack-attack", "~> 6.7"

# Circuit breakers
gem "circuitbox", "~> 2.0"

# ML embeddings
gem "informers", "~> 1.0"

# Serializers
gem "blueprinter", "~> 1.0"

# pgvector
gem "neighbor", "~> 0.4"

# CORS
gem "rack-cors", "~> 3.0"

# API docs
gem "rswag-api", "~> 2.13"
gem "rswag-ui", "~> 2.13"

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "rspec-rails", "~> 8.0"
  gem "factory_bot_rails", "~> 6.4"
  gem "faker", "~> 3.2"
  gem "vcr", "~> 6.2"
  gem "webmock", "~> 3.23"
  gem "rswag-specs", "~> 2.13"
end

group :test do
  gem "shoulda-matchers", "~> 7.0"
  gem "database_cleaner-active_record", "~> 2.1"
end
