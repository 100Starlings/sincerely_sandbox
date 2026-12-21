Rails.application.routes.draw do
  # Devise authentication
  devise_for :users, skip: :registrations, controllers: { sessions: "users/sessions" }

  # Sign-up only. Devise's edit and update would let a verified user take an address that was never
  # verified, and see its notifications in public mode.
  devise_scope :user do
    get  "users/sign_up", to: "users/registrations#new",    as: :new_user_registration
    post "users",         to: "users/registrations#create", as: :user_registration
  end

  # AWS SES email verification
  get  "verification/pending", to: "verifications#pending", as: :pending_verification
  post "verification/check",   to: "verifications#check_status", as: :check_verification
  post "verification/additional", to: "verifications#verify_additional_email", as: :verify_additional_email

  # Sincerely dashboard
  mount Sincerely::Engine, at: "/sincerely"

  # Webhook endpoints for delivery events
  resources :ses_webhooks, only: :create
  resources :mailjet_webhooks, only: :create

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Developer Hub landing page
  root "dashboard#index"
end
