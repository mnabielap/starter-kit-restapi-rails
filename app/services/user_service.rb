# frozen_string_literal: true

class UserService
  class << self
    def create_user(params)
      user = User.new(params)
      user.save!
      user
    end

    def get_users(filters = {}, sort_by = nil)
      query = User.all

      # Search Logic
      if filters[:search].present?
        search_term = "%#{filters[:search].downcase}%"
        exact_term = filters[:search]
        
        case filters[:scope]&.downcase
        when 'name'
          query = query.where('LOWER(name) LIKE ?', search_term)
        when 'email'
          query = query.where('LOWER(email) LIKE ?', search_term)
        when 'id'
          query = query.where(id: exact_term) if valid_uuid?(exact_term)
        else
          if valid_uuid?(exact_term)
            query = query.where('LOWER(name) LIKE :term OR LOWER(email) LIKE :term OR id = :uuid', term: search_term, uuid: exact_term)
          else
            query = query.where('LOWER(name) LIKE :term OR LOWER(email) LIKE :term', term: search_term)
          end
        end
      end

      # Filter Logic
      query = query.where(role: filters[:role]) if filters[:role].present?

      # Sorting Logic
      if sort_by.present?
        field, direction = sort_by.split(':')
        
        # Convert frontend camelCase (createdAt) to database snake_case (created_at)
        field = field.underscore 
        direction = %w[asc desc].include?(direction&.downcase) ? direction.downcase : 'desc'
        
        allowed_fields = %w[id name email role created_at updated_at]
        
        if allowed_fields.include?(field)
          query = query.order("#{field} #{direction}")
        else
          query = query.order(created_at: :desc)
        end
      else
        query = query.order(created_at: :desc)
      end

      query
    end

    def get_user_by_id(id)
      User.find(id)
    end

    def update_user(user, params)
      user.update!(params)
      user
    end

    def delete_user(user)
      user.destroy!
    end

    private

    def valid_uuid?(string)
      string.match?(/\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i)
    end
  end
end