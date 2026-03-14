# frozen_string_literal: true

module ErrorHandler
  extend ActiveSupport::Concern

  class InvalidToken < StandardError; end

  included do
    rescue_from StandardError, with: :standard_error
    rescue_from ActiveRecord::RecordNotFound, with: :not_found
    rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
    rescue_from Pundit::NotAuthorizedError, with: :forbidden
    rescue_from ErrorHandler::InvalidToken, with: :unauthorized
  end

  private

  def standard_error(error)
    render json: { message: error.message }, status: :internal_server_error
  end

  def not_found(_error)
    render json: { message: 'Not found' }, status: :not_found
  end

  def unprocessable_entity(error)
    render json: { 
      message: 'Validation error', 
      errors: error.record.errors.messages 
    }, status: :bad_request
  end

  def forbidden(_error)
    # Returns 403 Forbidden to pass the RBAC Attack Test
    render json: { message: 'Forbidden: Access denied' }, status: :forbidden
  end

  def unauthorized(error)
    render json: { message: error.message || 'Unauthorized' }, status: :unauthorized
  end
end