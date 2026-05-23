Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: 'users/registrations' }

  # Public pages
  root "home#index"
  get "about", to: "home#about"

  # Authenticated pages
  authenticate :user do
    get "dashboard", to: "dashboard#index"

    # Profile management
    resources :profiles, only: [:show, :edit, :update] do
      member do
        post :add_skill
        delete :remove_skill
        post :toggle_status
      end
    end

    # Search & filters
    get "search", to: "search#index"

    # Bookmarks
    resources :bookmarks, only: [:create, :destroy]

    # Swap requests
    resources :swap_requests, only: [:index, :create, :update]

    # Chat Rooms & Messages
    resources :chat_rooms, only: [:index, :show, :create] do
      resources :messages, only: [:create]
    end

    # Reviews & Ratings
    resources :reviews, only: [:create]

    # Notifications
    resources :notifications, only: [:index] do
      member do
        post :mark_as_read
      end
      collection do
        post :mark_all_as_read
      end
    end

    # Admin Panel
    get "admin", to: "admin#index"
    namespace :admin do
      resources :users, only: [:index, :destroy] do
        member do
          post :toggle_admin
        end
      end
      resources :reviews, only: [:destroy]
    end
  end

  # Health Check & PWA
  get "up" => "rails/health#show", as: :rails_health_check
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
