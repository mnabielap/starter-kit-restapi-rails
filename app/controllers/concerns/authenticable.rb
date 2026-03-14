# frozen_string_literal: true

module Authenticable
  extend ActiveSupport::Concern

  included do
    attr_reader :current_user
  end

  def authenticate_request!
    header = request.headers['Authorization']
    raise ErrorHandler::InvalidToken, 'Missing Authorization header' unless header.present?

    parts = header.split(' ')
    raise ErrorHandler::InvalidToken, 'Invalid Authorization header format' if parts.length != 2 || parts[0] != 'Bearer'

    token_string = parts[1]
    decoded = JsonWebToken.decode(token_string)

    raise ErrorHandler::InvalidToken, 'Invalid token type' unless decoded[:type] == 'access'

    @current_user = User.find(decoded[:sub])
  rescue ActiveRecord::RecordNotFound
    raise ErrorHandler::InvalidToken, 'User not found'
  end
end