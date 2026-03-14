# frozen_string_literal: true

class TokenService
  class << self
    def generate_auth_tokens(user)
      access_expires = ENV.fetch('JWT_ACCESS_EXPIRATION_MINUTES', 30).to_i.minutes.from_now
      access_token = JsonWebToken.encode({ sub: user.id, type: 'access' }, access_expires)

      refresh_expires = ENV.fetch('JWT_REFRESH_EXPIRATION_DAYS', 30).to_i.days.from_now
      refresh_token = JsonWebToken.encode({ sub: user.id, type: Token::TYPES[:refresh] }, refresh_expires)

      save_token(refresh_token, user.id, refresh_expires, Token::TYPES[:refresh])

      {
        access: {
          token: access_token,
          expires: access_expires.iso8601
        },
        refresh: {
          token: refresh_token,
          expires: refresh_expires.iso8601
        }
      }
    end

    def save_token(token, user_id, expires, token_type)
      Token.create!(
        token: token,
        user_id: user_id,
        expires: expires,
        token_type: token_type
      )
    end

    def verify_token(token_string, token_type)
      token_record = Token.find_by(token: token_string, token_type: token_type, blacklisted: false)
      raise StandardError, 'Token not found or blacklisted' unless token_record

      # Will raise an error if the token is expired or invalid
      JsonWebToken.decode(token_record.token)
      
      token_record
    end
  end
end