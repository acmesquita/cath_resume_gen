Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }

  root "dashboard#show"

  resource :resume, only: %i[show edit update]

  namespace :admin do
    resources :resume_layouts
    resources :users
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
