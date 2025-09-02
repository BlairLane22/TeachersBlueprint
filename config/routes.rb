Rails.application.routes.draw do
  get "analytics/index"
  get "analytics/curriculum_coverage"
  get "analytics/engagement_analytics"
  get "analytics/time_balance"
  devise_for :users, controllers: {
    registrations: 'users/registrations'
  }

  # Root route
  root "home#index"

  # Static pages
  get "pricing", to: "home#pricing"

  # Dashboard
  get "dashboard", to: "dashboard#index"
  get "dashboard/profile", to: "dashboard#profile"
  patch "dashboard/profile", to: "dashboard#update_profile"
  post "dashboard/mark_notification_read/:id", to: "dashboard#mark_notification_read"
  get "dashboard/activity", to: "dashboard#activity"

  # Lesson Plans
  resources :lesson_plans do
    member do
      get :export_pdf
      get :export_docx
      get :export_google_docs
      get :duplicate
      post :duplicate
    end

    collection do
      post :generate_ai_lesson
    end

    resources :ratings, only: [:create, :update, :destroy]

    resources :collaborations do
      member do
        patch :accept
        patch :decline
      end

      collection do
        post :share_via_email
        post :generate_share_link
      end
    end
  end

  # Calendar
  get "calendar", to: "calendar#index"
  post "calendar/schedule_lesson", to: "calendar#schedule_lesson"
  delete "calendar/unschedule_lesson/:id", to: "calendar#unschedule_lesson", as: 'unschedule_lesson'
  patch "calendar/update_schedule/:id", to: "calendar#update_schedule", as: 'update_schedule'
  patch "calendar/move_lesson/:id", to: "calendar#move_lesson", as: 'move_lesson'
  get "calendar/edit_schedule/:id", to: "calendar#edit_schedule", as: 'edit_schedule'

  # Analytics
  get "analytics", to: "analytics#index"
  get "analytics/curriculum_coverage", to: "analytics#curriculum_coverage"
  get "analytics/engagement_analytics", to: "analytics#engagement_analytics"
  get "analytics/time_balance", to: "analytics#time_balance"

  # Public lesson plans library
  get "library", to: "lesson_plans#library"
  get "library/search", to: "lesson_plans#search"

  # Subjects and Grade Levels (for admin)
  resources :subjects, only: [:index, :show]
  resources :grade_levels, only: [:index, :show]

  # User subscriptions
  resources :subscriptions, only: [:index, :show, :new, :create, :update] do
    member do
      patch :cancel
    end
  end

  # Billing
  get "billing", to: "billing#index"
  post "billing/create_checkout_session", to: "billing#create_checkout_session"
  post "billing/add_payment_method", to: "billing#add_payment_method"
  get "billing/success", to: "billing#success"
  get "billing/cancel", to: "billing#cancel"

  # Error pages
  match "/404", to: "errors#not_found", via: :all
  match "/500", to: "errors#internal_server_error", via: :all
  match "/422", to: "errors#unprocessable_entity", via: :all

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
