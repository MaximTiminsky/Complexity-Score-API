require "swagger_helper"

RSpec.describe "Complexity Score API", type: :request do
  path "/complexity-score" do
    post "Create job for complexity score calculation" do
      tags "Complexity Score"
      consumes "application/json"
      produces "application/json"

      parameter name: :words, in: :body, schema: {
        type: :array,
        items: { type: :string },
        example: %w[happy sad]
      }

      response "202", "Job created" do
        let(:words) { %w[happy sad] }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["job_id"]).to be_present
        end
      end

      response "400", "Invalid request body" do
        let(:words) { "invalid_payload" }
        run_test!
      end
    end
  end

  path "/complexity-score/{job_id}" do
    get "Get job status and result" do
      tags "Complexity Score"
      produces "application/json"

      parameter name: :job_id, in: :path, type: :string

      response "200", "Status returned" do
        let(:job_id) { "123" }

        before do
          allow(ComplexityScore::StatusService).to receive(:call)
                                                     .with(job_id)
                                                     .and_return(status: "pending")
        end

        run_test!
      end

      response "200", "Job not found" do
        let(:job_id) { "missing" }

        before do
          allow(ComplexityScore::StatusService).to receive(:call)
                                                     .with(job_id)
                                                     .and_return(status: "not_found")
        end

        run_test!
      end
    end
  end
end
