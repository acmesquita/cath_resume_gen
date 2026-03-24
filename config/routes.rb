Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }

  root "dashboard#show"

  resource :resume, only: %i[show edit update]

  scope module: :public do
    get "r/:slug", to: "resumes#show", as: :public_resume,
                   constraints: { slug: /[a-z0-9]+(?:-[a-z0-9]+)*/ }
  end

  namespace :admin do
    get "metrics", to: "metrics#index", as: :metrics
    resources :resume_layouts
    resources :users
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
