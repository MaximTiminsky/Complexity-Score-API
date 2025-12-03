# frozen_string_literal: true

module ComplexityScore
  class ProcessorService
    def self.call(job_id)
      redis.set("complexity_score:#{job_id}:status", "in_progress")

      words = JSON.parse(redis.get("complexity_score:#{job_id}:words"))
      result = {}
      words.each do |word|
        data = DictionaryClient.fetch(word)

        synonyms     = data[:synonyms].count
        antonyms     = data[:antonyms].count
        definitions  = data[:definitions].count.nonzero? || 1

        result[word] = ((synonyms + antonyms).to_f / definitions).round(2)
      end

      redis.set("complexity_score:#{job_id}:status", "completed")
      redis.set("complexity_score:#{job_id}:result", result.to_json)

    rescue => e
      redis.set("complexity_score:#{job_id}:status", "failed")
      redis.set("complexity_score:#{job_id}:error", e.message)
    end

    def self.redis
      RedisSupport.current
    end
  end
end
