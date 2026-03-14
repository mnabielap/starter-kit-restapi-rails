# frozen_string_literal: true

module Api
  module V1
    class PasswordsController < ApplicationController
      def forgot
        AuthService.forgot_password(params[:email])
        head :no_content
      end

      def reset
        AuthService.reset_password(params[:token], params[:password])
        head :no_content
      end
    end
  end
end