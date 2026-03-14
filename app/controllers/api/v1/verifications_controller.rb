# frozen_string_literal: true

module Api
  module V1
    class VerificationsController < ApplicationController
      before_action :authenticate_request!, only: [:send_email]

      def send_email
        AuthService.send_verification_email(@current_user)
        head :no_content
      end

      def verify
        AuthService.verify_email(params[:token])
        head :no_content
      end
    end
  end
end