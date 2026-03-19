class ApplicationJob < ActiveJob::Base
  retry_on Ai::ClaudeClient::RateLimitError, wait: :polynomially_longer, attempts: 5, jitter: 0.15
  retry_on Faraday::TimeoutError, wait: 5.seconds, attempts: 3
  retry_on ActiveRecord::Deadlocked, wait: 3.seconds, attempts: 3

  discard_on ActiveJob::DeserializationError
  discard_on ActiveRecord::RecordNotFound

  around_perform do |job, block|
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    Rails.logger.info "[#{job.class.name}] Starting job_id=#{job.job_id}"
    block.call
    duration = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000).round
    Rails.logger.info "[#{job.class.name}] Completed in #{duration}ms job_id=#{job.job_id}"
  rescue => e
    Rails.logger.error "[#{job.class.name}] Failed: #{e.class} #{e.message} job_id=#{job.job_id}"
    raise
  end
end
