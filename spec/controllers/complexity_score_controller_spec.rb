# frozen_string_literal: true

require "rails_helper"

RSpec.describe ComplexityScoreController, type: :controller do
  describe "POST #create" do
    let(:words) { %w[happy sad] }
    let(:job_id) { "job123" }
    let(:service) { instance_double(ComplexityScore::CreateService) }

    before do
      allow(ComplexityScore::CreateService).to receive(:new).and_return(service)
    end

    it "calls CreateService with the words and returns job_id" do
      post :create, params: { _json: words }, as: :json
      expect(response).to have_http_status(:accepted)
      expect(JSON.parse(response.body)["job_id"]).to be_present
    end
  end

  describe "GET #show" do
    let(:job_id) { "job123" }
    let(:redis) { RedisSupport.current }

    before do
      allow(RedisSupport).to receive(:current).and_return(redis)
      allow(redis).to receive(:get).and_call_original
    end

    it "returns completed status with result" do
      allow(redis).to receive(:get).with("complexity_score:#{job_id}:status").and_return("completed")
      allow(redis).to receive(:get).with("complexity_score:#{job_id}:result")
                                   .and_return({ "happy" => 3.5, "sad" => 2.0 }.to_json)

      get :show, params: { id: job_id }
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["status"]).to eq("completed")
      expect(body["result"]).to eq({ "happy" => 3.5, "sad" => 2.0 })
    end

    it "returns pending status when job is not finished" do
      allow(redis).to receive(:get).with("complexity_score:#{job_id}:status").and_return("pending")

      get :show, params: { id: job_id }
      body = JSON.parse(response.body)
      expect(body["status"]).to eq("pending")
    end

    it "returns failed status with error" do
      allow(redis).to receive(:get).with("complexity_score:#{job_id}:status").and_return("failed")
      allow(redis).to receive(:get).with("complexity_score:#{job_id}:error").and_return("some error")

      get :show, params: { id: job_id }
      body = JSON.parse(response.body)
      expect(body["status"]).to eq("failed")
      expect(body["error"]).to eq("some error")
    end

    it "returns not_found when job does not exist" do
      allow(redis).to receive(:get).with("complexity_score:missing-job:status").and_return(nil)

      get :show, params: { id: "missing-job" }
      body = JSON.parse(response.body)
      expect(body["status"]).to eq("not_found")
    end
  end
end
