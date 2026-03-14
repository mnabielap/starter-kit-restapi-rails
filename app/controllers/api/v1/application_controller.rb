# frozen_string_literal: true

module Api
  module V1
    class ApplicationController < ActionController::API
      include ErrorHandler
      include Authenticable
      include Paginable
      include Pundit::Authorization
      
    end
  end
end