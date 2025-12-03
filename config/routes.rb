require "sidekiq/web"

Rails.application.routes.draw do
  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"
  mount Sidekiq::Web => "/sidekiq"

  # resources :complexity_score, only: [:create, :show] - in case we can use snake_case instead of kebab-case
  post "/complexity-score", to: "complexity_score#create"
  get  "/complexity-score/:id", to: "complexity_score#show"
end
