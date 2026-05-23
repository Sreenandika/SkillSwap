class ProfilesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user, only: [:show, :edit, :update, :add_skill, :remove_skill]

  def show
    @reviews = @user.reviews_received.includes(:reviewer).order(created_at: :desc)
    @teach_skills = @user.teach_skills
    @learn_skills = @user.learn_skills
    @badges = @user.achievement_badges
    @completed_swaps_count = SwapRequest.where(sender_id: @user.id).or(SwapRequest.where(receiver_id: @user.id)).where(status: 'completed').count
    @bookmark = current_user.bookmarks.find_by(bookmarked_user: @user)
    
    # Check if there is an active swap request between them
    @active_swap = SwapRequest.where(
      "(sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?)",
      current_user.id, @user.id, @user.id, current_user.id
    ).order(created_at: :desc).first
  end

  def edit
    redirect_to profile_path(current_user) unless @user == current_user
  end

  def update
    if @user == current_user
      if @user.update(user_params)
        redirect_to profile_path(@user), notice: "Profile updated successfully!"
      else
        render :edit, status: :unprocessable_entity
      end
    else
      redirect_to root_path, alert: "Unauthorized action."
    end
  end

  def add_skill
    if @user == current_user
      skill_name = params[:skill_name].to_s.strip
      category = params[:category].to_s.strip
      skill_type = params[:skill_type].to_s.strip # 'teach' or 'learn'

      if skill_name.blank? || category.blank? || !%w[teach learn].include?(skill_type)
        redirect_to edit_profile_path(@user), alert: "Please provide both skill name and category."
        return
      end

      # Find or create skill
      skill = Skill.find_or_create_by!(name: skill_name, category: category)
      
      # Add UserSkill
      user_skill = @user.user_skills.new(skill: skill, skill_type: skill_type)

      if user_skill.save
        redirect_to edit_profile_path(@user), notice: "Skill added successfully!"
      else
        redirect_to edit_profile_path(@user), alert: user_skill.errors.full_messages.to_sentence
      end
    else
      redirect_to root_path, alert: "Unauthorized action."
    end
  end

  def remove_skill
    if @user == current_user
      user_skill = @user.user_skills.find_by(skill_id: params[:skill_id], skill_type: params[:skill_type])
      if user_skill&.destroy
        redirect_to edit_profile_path(@user), notice: "Skill removed successfully!"
      else
        redirect_to edit_profile_path(@user), alert: "Skill could not be found or removed."
      end
    else
      redirect_to root_path, alert: "Unauthorized action."
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:full_name, :username, :bio, :location, :profile_image)
  end
end
