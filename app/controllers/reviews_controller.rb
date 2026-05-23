class ReviewsController < ApplicationController
  before_action :authenticate_user!

  def create
    @reviewed_user = User.find(params[:reviewed_user_id])
    
    @review = current_user.reviews_written.new(
      reviewed_user: @reviewed_user,
      rating: params[:rating],
      comment: params[:comment]
    )

    if @review.save
      redirect_to profile_path(@reviewed_user), notice: "Your review has been posted successfully!"
    else
      redirect_to profile_path(@reviewed_user), alert: @review.errors.full_messages.to_sentence
    end
  end
end
