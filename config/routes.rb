require 'sidekiq/web'

Rails.application.routes.draw do
  mount Sidekiq::Web => '/sidekiq'

  namespace :api do
    namespace :v1 do
      resources :processing_requests do
        member do
          patch :cancel
        end
      end
    end
  end
end