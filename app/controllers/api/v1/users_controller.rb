# frozen_string_literal: true

module Api
  module V1
    class UsersController < ApplicationController
      before_action :authenticate_request!
      before_action :set_user, only: %i[show update destroy]

      def index
        authorize User 
        
        query = UserService.get_users(filter_params, params[:sortBy])
        render_paginated(query, UserSerializer)
      end

      def show
        authorize @user 
        render json: UserSerializer.render_as_hash(@user), status: :ok
      end

      def create
        authorize User 
        user = UserService.create_user(user_params)
        render json: UserSerializer.render_as_hash(user), status: :created
      end

      def update
        authorize @user 
        updated_user = UserService.update_user(@user, update_params)
        render json: UserSerializer.render_as_hash(updated_user), status: :ok
      end

      def destroy
        authorize @user 
        UserService.delete_user(@user)
        head :no_content
      end

      private

      def set_user
        @user = UserService.get_user_by_id(params[:id])
      end

      def user_params
        params.permit(:name, :email, :password, :role)
      end

      def update_params
        # Admins can update roles, but if not provided, it won't overwrite existing ones
        params.permit(:name, :email, :password, :role)
      end

      def filter_params
        params.permit(:search, :scope, :role)
      end
    end
  end
end