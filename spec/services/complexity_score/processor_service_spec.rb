# frozen_string_literal: true

require "rails_helper"

RSpec.describe ComplexityScore::ProcessorService do
  let(:job_id) { "job123" }
  let(:words) { %w[happy sad] }
  let(:redis) { MockRedis.new }

  before do
    allow(RedisSupport).to receive(:current).and_return(redis)
    redis.set("complexity_score:#{job_id}:status", "pending")
    redis.set("complexity_score:#{job_id}:words", words.to_json)
  end

  it "calculates complexity score and saves result to Redis" do
    allow(ComplexityScore::DictionaryClient).to receive(:fetch).with("happy").and_return(
      definitions: %w[one two],
      synonyms: [ "bright" ],
      antonyms: [ "unhappy" ]
    )

    allow(ComplexityScore::DictionaryClient).to receive(:fetch).with("sad").and_return(
      definitions: [ "one" ],
      synonyms: [],
      antonyms: []
    )

    described_class.call(job_id)

    expect(redis.get("complexity_score:#{job_id}:status")).to eq("completed")

    result = JSON.parse(redis.get("complexity_score:#{job_id}:result"))

    expect(result["happy"]).to eq(1.0)  # (1 syn + 1 ant) / 2 definitions
    expect(result["sad"]).to eq(0.0)    # (0 + 0) / 1
  end

  it "handles exceptions and marks job as failed" do
    allow(ComplexityScore::DictionaryClient).to receive(:fetch).and_raise("API error")

    described_class.call(job_id)

    expect(redis.get("complexity_score:#{job_id}:status")).to eq("failed")
    expect(redis.get("complexity_score:#{job_id}:error")).to match("API error")
  end
end
