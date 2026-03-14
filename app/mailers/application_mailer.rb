# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch('EMAIL_FROM', 'support@yourapp.com')
  layout 'mailer'
end