require "redis"

module RedisSupport
  def self.current
    @client ||= Redis.new(
      url: ENV.fetch("REDIS_URL", "redis://localhost:6379")
    )
  end
end
