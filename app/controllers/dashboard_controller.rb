class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @user = current_user
    @completion_rate = @user.profile_completion_percentage
    
    # Matching logic
    @suggested_matches = @user.matches.take(4)

    # Swap requests
    @pending_received_requests = @user.received_swap_requests.where(status: 'pending').includes(:sender, :offered_skill, :requested_skill)
    @pending_sent_requests = @user.sent_swap_requests.where(status: 'pending').includes(:receiver, :offered_skill, :requested_skill)

    # Recent Chats
    @recent_chats = ChatRoom.where("sender_id = ? OR receiver_id = ?", @user.id, @user.id)
                            .includes(:sender, :receiver, :messages)
                            .sort_by { |room| room.messages.last&.created_at || room.created_at }
                            .reverse
                            .take(4)

    # Notifications
    @unread_notifications = @user.notifications.where(read_status: false).order(created_at: :desc).limit(5)

    # Popular skills inside the system
    @popular_skills = Skill.joins(:user_skills)
                           .group('skills.id')
                           .select('skills.*, COUNT(user_skills.id) as users_count')
                           .order('users_count DESC')
                           .limit(5)

    # Activity Feed (recent events across the system)
    @activities = []
    # Recent reviews
    Review.order(created_at: :desc).limit(3).each do |review|
      @activities << {
        time: review.created_at,
        icon: "💬",
        text: "#{review.reviewer.full_name} reviewed #{review.reviewed_user.full_name}: \"#{review.comment.truncate(30)}\""
      }
    end
    # Recent completed swaps
    SwapRequest.where(status: 'completed').order(updated_at: :desc).limit(3).each do |swap|
      @activities << {
        time: swap.updated_at,
        icon: "🤝",
        text: "#{swap.sender.full_name} and #{swap.receiver.full_name} successfully swapped #{swap.offered_skill.name} for #{swap.requested_skill.name}!"
      }
    end
    # Recent users
    User.order(created_at: :desc).limit(3).each do |new_user|
      @activities << {
        time: new_user.created_at,
        icon: "👋",
        text: "#{new_user.full_name} (@#{new_user.username}) joined SkillSwap as an #{new_user.teach_skills.any? ? 'Instructor' : 'Learner'}!"
      }
    end

    @activities = @activities.sort_by { |a| a[:time] }.reverse.take(5)
  end
end
