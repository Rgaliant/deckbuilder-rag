module Metrics
  class PercentileStore
    KEY_PREFIX = "metrics:latency"
    MAX_SAMPLES = 10_000
    TTL = 7.days.to_i

    def self.record(value)
      REDIS_POOL.with do |redis|
        key = "#{KEY_PREFIX}:#{Date.today}"
        redis.zadd(key, value.to_f, "#{Time.current.to_f}:#{value}")
        redis.zremrangebyrank(key, 0, -(MAX_SAMPLES + 1))
        redis.expire(key, TTL)
      end
    rescue => e
      Rails.logger.warn "PercentileStore.record failed: #{e.message}"
    end

    def self.percentiles(days: 1)
      keys = (0...days).map { |d| "#{KEY_PREFIX}:#{d.days.ago.to_date}" }

      REDIS_POOL.with do |redis|
        all_values = keys.flat_map do |key|
          redis.zrange(key, 0, -1).map { |v| v.split(":").last.to_f }
        end.sort

        return { p50: 0, p95: 0, p99: 0 } if all_values.empty?

        {
          p50: percentile(all_values, 50),
          p95: percentile(all_values, 95),
          p99: percentile(all_values, 99)
        }
      end
    rescue => e
      Rails.logger.warn "PercentileStore.percentiles failed: #{e.message}"
      { p50: 0, p95: 0, p99: 0 }
    end

    def self.percentile(sorted, pct)
      return 0 if sorted.empty?
      idx = ((pct / 100.0) * (sorted.size - 1)).round
      sorted[idx].to_i
    end
  end
end
