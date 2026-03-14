# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  # Equivalent to RequireAdmin for GET /users
  def index?
    user.role == 'admin'
  end

  # Equivalent to RequireAdminOrSelf for GET /users/:id
  def show?
    user.role == 'admin' || user.id == record.id
  end

  # Equivalent to RequireAdmin for POST /users
  def create?
    user.role == 'admin'
  end

  # Equivalent to RequireAdmin for PATCH /users/:id
  def update?
    user.role == 'admin'
  end

  # Equivalent to RequireAdmin for DELETE /users/:id
  def destroy?
    user.role == 'admin'
  end
end