require "sidekiq"
require "sidekiq-cron"

Sidekiq.configure_server do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0"), size: 15 }

  config.on(:startup) do
    schedule_file = Rails.root.join("config", "sidekiq.yml")
    if File.exist?(schedule_file)
      schedule = YAML.load_file(schedule_file)
      if schedule[:cron]
        schedule[:cron].each do |name, config_hash|
          Sidekiq::Cron::Job.create(name: name, **config_hash.transform_keys(&:to_sym))
        end
      end
    end
  end
end

Sidekiq.configure_client do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0"), size: 5 }
end
