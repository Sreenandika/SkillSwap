class Admin::ReviewsController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_admin!

  def destroy
    review = Review.find(params[:id])
    reviewed_user = review.reviewed_user
    review.destroy
    reviewed_user.recalculate_rating!

    redirect_to admin_path, notice: "Review has been removed and user rating recalculated."
  end

  private

  def ensure_admin!
    unless current_user.admin?
      redirect_to root_path, alert: "Access denied."
    end
  end
end
