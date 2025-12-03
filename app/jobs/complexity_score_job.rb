# frozen_string_literal: true

class ComplexityScoreJob
  include Sidekiq::Job

  def perform(job_id)
    ComplexityScore::ProcessorService.call(job_id)
  end
end
