# frozen_string_literal: true

class ComplexityScoreController < ApplicationController
  def create
    return render json: { error: "Invalid input: array required" }, status: :bad_request unless words.is_a?(Array)

    job_id = ComplexityScore::CreateService.call(words.map(&:to_s))
    render json: { job_id: job_id }, status: :accepted
  end

  def show
    render json: ComplexityScore::StatusService.call(params[:id])
  end

  private

  def words
    params.require(:_json)
  end
end
