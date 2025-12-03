# frozen_string_literal: true

require "rails_helper"

RSpec.describe ComplexityScore::StatusService do
  let(:redis) { MockRedis.new }
  let(:job_id) { "job-123" }

  before do
    stub_const("RedisSupport", double(current: redis))
  end

  describe ".call" do
    context "when job_id does not exist" do
      it "returns not_found" do
        expect(described_class.call(job_id)).to eq(status: "not_found")
      end
    end

    context "when status is pending" do
      it "returns pending" do
        redis.set("complexity_score:#{job_id}:status", "pending")

        expect(described_class.call(job_id)).to eq(status: "pending")
      end
    end

    context "when status is in_progress" do
      it "returns in_progress" do
        redis.set("complexity_score:#{job_id}:status", "in_progress")

        expect(described_class.call(job_id)).to eq(status: "in_progress")
      end
    end

    context "when status is completed" do
      it "returns completed with parsed result" do
        redis.set("complexity_score:#{job_id}:status", "completed")
        redis.set(
          "complexity_score:#{job_id}:result",
          { score: 5.5, tokens: 100 }.to_json
        )

        expect(described_class.call(job_id)).to eq(
                                                  status: "completed",
                                                  result: { "score" => 5.5, "tokens" => 100 }
                                                )
      end
    end

    context "when status is something else (failed)" do
      it "returns failed and error message" do
        redis.set("complexity_score:#{job_id}:status", "failed")
        redis.set("complexity_score:#{job_id}:error", "boom")

        expect(described_class.call(job_id)).to eq(
                                                  status: "failed",
                                                  error: "boom"
                                                )
      end
    end

    context "when status is unknown (also treated as failed)" do
      it "returns failed and error" do
        redis.set("complexity_score:#{job_id}:status", "weird")
        redis.set("complexity_score:#{job_id}:error", "unexpected status")

        expect(described_class.call(job_id)).to eq(
                                                  status: "failed",
                                                  error: "unexpected status"
                                                )
      end
    end
  end
end
