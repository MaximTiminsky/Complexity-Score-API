# frozen_string_literal: true

module ComplexityScore
  class CreateService
    def self.call(words)
      job_id = SecureRandom.uuid
      redis.set("complexity_score:#{job_id}:status", "pending")
      redis.set("complexity_score:#{job_id}:words", words.to_json)
      ComplexityScoreJob.perform_async(job_id)

      job_id
    end

    def self.redis
      RedisSupport.current
    end
  end
end
