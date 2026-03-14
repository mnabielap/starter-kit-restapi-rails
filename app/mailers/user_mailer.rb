# frozen_string_literal: true

class UserMailer < ApplicationMailer
  def reset_password_email(user, token)
    frontend_url = ENV.fetch('FRONTEND_URL', 'http://localhost:3000')
    reset_url = "#{frontend_url}/reset-password?token=#{token}"
    
    body_text = "Dear user,\n\nTo reset your password, click on this link: #{reset_url}\n\nIf you did not request any password resets, then ignore this email."

    mail(
      to: user.email,
      subject: 'Reset Password',
      body: body_text,
      content_type: 'text/plain'
    )
  end

  def verification_email(user, token)
    frontend_url = ENV.fetch('FRONTEND_URL', 'http://localhost:3000')
    verify_url = "#{frontend_url}/verify-email?token=#{token}"

    body_text = "Dear user,\n\nTo verify your email, click on this link: #{verify_url}\n\nIf you did not create an account, then ignore this email."

    mail(
      to: user.email,
      subject: 'Email Verification',
      body: body_text,
      content_type: 'text/plain'
    )
  end
end