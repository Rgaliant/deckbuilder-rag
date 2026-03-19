module Metrics
  class RequestTracker
    def self.track(event_type:, session_id: nil, request_id: nil, &block)
      start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      result = block.call
      duration = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000).round

      MetricEvent.record(
        event_type: event_type,
        session_id: session_id,
        request_id: request_id,
        duration_ms: duration
      )

      result
    rescue => e
      MetricEvent.record(
        event_type: event_type,
        session_id: session_id,
        request_id: request_id,
        metadata: { error: e.class.name }
      )
      raise
    end
  end
end
