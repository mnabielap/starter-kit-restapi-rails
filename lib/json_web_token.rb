# frozen_string_literal: true

require 'jwt'

class JsonWebToken
  # Fetches the secret from the environment variable
  SECRET_KEY = ENV.fetch('JWT_SECRET', Rails.application.credentials.secret_key_base).to_s

  class << self
    def encode(payload, exp = 30.minutes.from_now)
      payload[:exp] = exp.to_i
      payload[:iat] = Time.current.to_i
      JWT.encode(payload, SECRET_KEY)
    end

    def decode(token)
      decoded = JWT.decode(token, SECRET_KEY)[0]
      HashWithIndifferentAccess.new(decoded)
    rescue JWT::DecodeError, JWT::ExpiredSignature => e
      raise ExceptionHandler::InvalidToken, e.message
    end
  end
end