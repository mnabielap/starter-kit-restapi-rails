# frozen_string_literal: true

class Token < ApplicationRecord
  belongs_to :user

  # Constants matching your Go token types
  TYPES = {
    refresh: 'refresh',
    reset_password: 'resetPassword',
    verify_email: 'verifyEmail'
  }.freeze

  # Validations
  validates :token, presence: true, uniqueness: true
  validates :token_type, presence: true, inclusion: { in: TYPES.values }
  validates :expires, presence: true

  # Helper scopes
  scope :active, -> { where(blacklisted: false) }
  scope :valid_tokens, -> { active.where('expires > ?', Time.current) }
end