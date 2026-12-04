Rails.application.routes.draw do
  root to: redirect("/requests")

  get "/login", to: "sessions#new", as: "login"
  post "/login", to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: "logout"

  resources :maintenance_requests, path: "requests", only: %i[index show new create] do
    member do
      patch :assign
      patch :resolve
      patch :reopen
    end
    resources :messages, only: %i[create]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end