class SearchController < ApplicationController
  before_action :authenticate_user!

  def index
    @query = params[:query].to_s.strip
    @category = params[:category].to_s.strip
    @skill_type = params[:skill_type].to_s.strip # 'teach' or 'learn'
    @sort = params[:sort].to_s.strip # 'highest_rated', 'most_active', 'newest'

    # Base query excludes current user
    users_scope = User.where.not(id: current_user.id)

    # Filter by Skill query/category
    if @query.present? || @category.present? || @skill_type.present?
      users_scope = users_scope.joins(:skills)

      if @query.present?
        users_scope = users_scope.where(
          "skills.name LIKE :query OR users.full_name LIKE :query OR users.username LIKE :query OR users.location LIKE :query",
          query: "%#{@query}%"
        )
      end

      if @category.present?
        users_scope = users_scope.where("skills.category = ?", @category)
      end

      if @skill_type.present?
        users_scope = users_scope.where("user_skills.skill_type = ?", @skill_type)
      end
    end

    # Distinct scope to prevent duplicates from joins
    @users = users_scope.distinct

    # Sorting
    case @sort
    when 'highest_rated'
      @users = @users.order(rating: :desc)
    when 'most_active'
      @users = @users.order(learning_streak: :desc)
    when 'newest'
      @users = @users.order(created_at: :desc)
    else
      # Default: sort by rating & streak
      @users = @users.order(rating: :desc, learning_streak: :desc)
    end

    # Pagination using Kaminari
    @users = @users.page(params[:page]).per(9)

    # Categories list for search filter dropdown
    @categories = Skill::CATEGORIES.keys
  end
end
