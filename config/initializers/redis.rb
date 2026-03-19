require "connection_pool"

REDIS_POOL = ConnectionPool.new(size: 10, timeout: 3) do
  Redis.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0"))
end

# Convenience accessor
module AppRedis
  def self.call(&block)
    REDIS_POOL.with(&block)
  end
end
