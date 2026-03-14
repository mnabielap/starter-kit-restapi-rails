# frozen_string_literal: true

class UserSerializer < Blueprinter::Base
  identifier :id

  fields :name, :email, :role, :is_email_verified
  
  field :created_at do |user, _options|
    user.created_at&.strftime('%Y-%m-%d %H:%M:%S')
  end

  field :updated_at do |user, _options|
    user.updated_at&.strftime('%Y-%m-%d %H:%M:%S')
  end
end