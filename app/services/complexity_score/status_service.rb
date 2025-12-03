# frozen_string_literal: true

module ComplexityScore
  class StatusService
    def self.call(job_id)
      status = redis.get("complexity_score:#{job_id}:status")
      return { status: "not_found" } unless status

      case status
      when "pending", "in_progress"
        { status: status }
      when "completed"
        result = JSON.parse(redis.get("complexity_score:#{job_id}:result"))
        { status: "completed", result: result }
      else
        error = redis.get("complexity_score:#{job_id}:error")
        { status: "failed", error: error }
      end
    end

    def self.redis
      RedisSupport.current
    end
  end
end
