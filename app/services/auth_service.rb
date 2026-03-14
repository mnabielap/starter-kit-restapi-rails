# frozen_string_literal: true

class AuthService
  class << self
    def register(user_params)
      user = User.new(user_params)
      user.role = 'user' # Force default role
      user.save! # Raises ActiveRecord::RecordInvalid if validation fails

      tokens = TokenService.generate_auth_tokens(user)
      [user, tokens]
    end

    def login(email, password)
      user = User.find_by(email: email.downcase)
      
      # `authenticate` is provided by `has_secure_password` in the User model
      raise StandardError, 'Incorrect email or password' unless user&.authenticate(password)

      tokens = TokenService.generate_auth_tokens(user)
      [user, tokens]
    end

    def logout(refresh_token)
      token_record = TokenService.verify_token(refresh_token, Token::TYPES[:refresh])
      token_record.destroy!
    rescue StandardError
      raise StandardError, 'Not found'
    end

    def refresh_auth(refresh_token)
      token_record = TokenService.verify_token(refresh_token, Token::TYPES[:refresh])
      user = token_record.user
      
      token_record.destroy!
      TokenService.generate_auth_tokens(user)
    rescue StandardError
      raise StandardError, 'Please authenticate'
    end

    def forgot_password(email)
      user = User.find_by(email: email.downcase)
      return true unless user # Return true to prevent email enumeration

      expires = ENV.fetch('JWT_RESET_PASSWORD_EXPIRATION_MINUTES', 10).to_i.minutes.from_now
      reset_token = JsonWebToken.encode({ sub: user.id, type: Token::TYPES[:reset_password] }, expires)

      TokenService.save_token(reset_token, user.id, expires, Token::TYPES[:reset_password])
      
      # Deliver email asynchronously (requires ActiveJob/Redis in prod, sync in dev)
      UserMailer.reset_password_email(user, reset_token).deliver_later
      true
    end

    def reset_password(token_string, new_password)
      token_record = TokenService.verify_token(token_string, Token::TYPES[:reset_password])
      user = token_record.user

      user.password = new_password
      user.save!

      # Delete all reset tokens for this user so they can't be reused
      Token.where(user_id: user.id, token_type: Token::TYPES[:reset_password]).destroy_all
    rescue StandardError
      raise StandardError, 'Password reset failed'
    end

    def send_verification_email(user)
      expires = ENV.fetch('JWT_VERIFY_EMAIL_EXPIRATION_MINUTES', 10).to_i.minutes.from_now
      verify_token = JsonWebToken.encode({ sub: user.id, type: Token::TYPES[:verify_email] }, expires)

      TokenService.save_token(verify_token, user.id, expires, Token::TYPES[:verify_email])
      
      UserMailer.verification_email(user, verify_token).deliver_later
      true
    end

    def verify_email(token_string)
      token_record = TokenService.verify_token(token_string, Token::TYPES[:verify_email])
      user = token_record.user

      user.update!(is_email_verified: true)
      
      Token.where(user_id: user.id, token_type: Token::TYPES[:verify_email]).destroy_all
    rescue StandardError
      raise StandardError, 'Email verification failed'
    end
  end
end