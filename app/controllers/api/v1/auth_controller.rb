# frozen_string_literal: true

module Api
  module V1
    class AuthController < ApplicationController
      before_action :authenticate_request!, only: [:logout]

      def register
        user, tokens = AuthService.register(register_params)
        render json: { 
          user: UserSerializer.render_as_hash(user), 
          tokens: tokens 
        }, status: :created
      end

      def login
        user, tokens = AuthService.login(params[:email], params[:password])
        render json: { 
          user: UserSerializer.render_as_hash(user), 
          tokens: tokens 
        }, status: :ok
      end

      def logout
        AuthService.logout(params[:refreshToken])
        head :no_content 
      end

      def refresh_tokens
        tokens = AuthService.refresh_auth(params[:refreshToken])
        render json: tokens, status: :ok
      end

      private

      def register_params
        # Intentionally dropping 'role' to prevent hackers from mass-assigning 'admin'
        params.permit(:name, :email, :password)
      end
    end
  end
end