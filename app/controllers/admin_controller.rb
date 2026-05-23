class AdminController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_admin!

  def index
    # System statistics
    @total_users = User.count
    @total_swaps = SwapRequest.count
    @completed_swaps = SwapRequest.where(status: 'completed').count
    @total_reviews = Review.count
    @total_messages = Message.count
    
    # Active requests
    @pending_swaps_count = SwapRequest.where(status: 'pending').count
    @accepted_swaps_count = SwapRequest.where(status: 'accepted').count

    # Lists for management
    @users = User.order(created_at: :desc).page(params[:users_page]).per(10)
    @reviews = Review.includes(:reviewer, :reviewed_user).order(created_at: :desc).page(params[:reviews_page]).per(10)

    # Analytics charts (simple category distribution for views)
    @category_distribution = Skill.joins(:user_skills)
                                  .group('skills.category')
                                  .count
  end

  private

  def ensure_admin!
    unless current_user.admin?
      redirect_to root_path, alert: "Access denied. Administrator privileges required."
    end
  end
end
