# frozen_string_literal: true

require "rails_helper"

RSpec.describe ComplexityScore::CreateService do
  let(:words) { %w[happy sad angry] }
  let(:redis) { MockRedis.new }

  before do
    allow(RedisSupport).to receive(:current).and_return(redis)
    allow(ComplexityScoreJob).to receive(:perform_async).and_return("sidekiq123")
  end

  it "stores words and status in Redis and enqueues job" do
    job_id = ComplexityScore::CreateService.call(words)

    expect(redis.get("complexity_score:#{job_id}:status")).to eq("pending")
    expect(JSON.parse(redis.get("complexity_score:#{job_id}:words"))).to eq(words)

    expect(ComplexityScoreJob).to have_received(:perform_async).with(job_id)
  end
end
