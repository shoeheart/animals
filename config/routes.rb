Rails.application.routes.draw do
  # Health check endpoint for load balancers
  get "up" => "rails/health#show", as: :rails_health_check

  # Sidekiq Web UI (development only)
  if Rails.env.development?
    require "sidekiq/web"
    mount Sidekiq::Web => "/sidekiq"
  end

  # API namespace (REST + GraphQL)
  namespace :api do
    namespace :v1 do
      resources :animals, only: [:index, :show, :create, :update, :destroy]
      resources :people, only: [:index, :show, :create, :update, :destroy]
    end

    # GraphQL endpoint
    # post "/graphql", to: "graphql#execute"
  end

  # Web namespace (Hotwire)
  scope module: :web do
    root "dashboard#index"

    resources :animals do
      resource :adoption, only: [:new, :create, :destroy]
    end

    resources :people
  end
end
