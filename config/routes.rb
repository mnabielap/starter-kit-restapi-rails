# frozen_string_literal: true

Rails.application.routes.draw do
  scope module: :api do
    namespace :v1 do
      # Health Check
      get 'health', to: proc {[200, { 'Content-Type' => 'application/json' },[{ status: 'healthy', message: 'Server is running' }.to_json]] }

      # Auth Routes
      post 'auth/register',        to: 'auth#register'
      post 'auth/login',           to: 'auth#login'
      post 'auth/logout',          to: 'auth#logout'
      post 'auth/refresh-tokens',  to: 'auth#refresh_tokens'
      
      post 'auth/forgot-password', to: 'passwords#forgot'
      post 'auth/reset-password',  to: 'passwords#reset'
      
      post 'auth/send-verification-email', to: 'verifications#send_email'
      post 'auth/verify-email',            to: 'verifications#verify'

      # User Routes (Standard CRUD)
      resources :users, only: %i[index show create update destroy]
    end
  end
end