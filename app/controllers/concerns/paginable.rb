# frozen_string_literal: true

module Paginable
  extend ActiveSupport::Concern

  def render_paginated(query, serializer)
    # 1. Parse parameters safely
    page = params[:page].present? ? params[:page].to_i : 1
    page = 1 if page <= 0

    limit = params[:limit].present? ? params[:limit].to_i : 10
    limit = 1 if limit <= 0 # Prevent division by zero

    # 2. Calculate metadata
    total_results = query.count
    total_pages = (total_results.to_f / limit).ceil

    # 3. Apply native ActiveRecord Limit and Offset
    offset_value = (page - 1) * limit
    
    records = query.limit(limit).offset(offset_value)

    render json: {
      results: serializer.render_as_hash(records),
      page: page,
      limit: limit,
      totalPages: total_pages,
      totalResults: total_results
    }, status: :ok
  end
end