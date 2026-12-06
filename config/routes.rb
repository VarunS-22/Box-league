Rails.application.routes.draw do
  # Render and Docker probe /up, which checks boot and never queries the database.
  get "up", to: "rails/health#show", as: :rails_health_check
  # /ready adds a database round trip. Keep it for a manual or infrequent check: a probe
  # every few seconds would keep Neon from sleeping (see DEPLOY.md).
  get "ready", to: "readiness#show", as: :readiness_check

  get "manifest", to: "rails/pwa#manifest", as: :pwa_manifest
  get "privacy", to: "pages#privacy"
  get "terms", to: "pages#terms"

  # Error pages are reached through config.exceptions_app.
  match "/404", to: "errors#not_found", via: :all
  match "/422", to: "errors#unprocessable", via: :all
  match "/500", to: "errors#internal_error", via: :all

  root "leagues#index"

  get "/boxes/:box_id/matches/new/player_one_options", to: "boxes/matches#new_player_one_options", as: :new_box_match_player_one_options, defaults: {format: :json}
  get "/boxes/:box_id/matches/new/player_two_options", to: "boxes/matches#new_player_two_options", as: :new_box_match_player_two_options, defaults: {format: :json}
  resources :leagues, only: %i[index show new create edit update destroy] do
    resources :boxes, only: %i[index new create], module: :leagues
  end
  resources :boxes, only: %i[show edit update destroy] do
    resources :memberships, only: %i[index create], module: :boxes
    resources :matches, only: %i[index new create], module: :boxes
    # A box player's free times and upcoming matches; Book a match with them from their free times.
    resources :players, only: %i[show], module: :boxes do
      post :book, on: :member
    end
  end
  resources :memberships, only: %i[destroy]
  resources :availabilities, only: %i[index show new create edit update destroy]
  resources :matches, only: %i[index show edit update] do
    member do
      get :reschedule
      patch :submit_score
      patch :confirm_score
      patch :reject_score
      patch :cancel
    end
  end
  resource :standings, only: %i[show]
  resource :account, only: %i[show edit update]
end
