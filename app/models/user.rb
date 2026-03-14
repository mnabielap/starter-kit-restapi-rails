# frozen_string_literal: true

class User < ApplicationRecord
  # This single line handles Bcrypt password hashing
  has_secure_password

  # Associations
  has_many :tokens, dependent: :destroy

  # Validations
  validates :name, presence: true
  validates :email, presence: true, 
                    uniqueness: { case_sensitive: false }, 
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  
  validates :password, presence: true, length: { minimum: 8 }, if: -> { new_record? || !password.nil? }
  validates :role, inclusion: { in: %w[user admin] }

  # Callbacks
  before_save :downcase_email

  private

  def downcase_email
    self.email = email.downcase if email.present?
  end
end