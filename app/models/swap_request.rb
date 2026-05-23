class SwapRequest < ApplicationRecord
  belongs_to :sender, class_name: 'User'
  belongs_to :receiver, class_name: 'User'
  belongs_to :offered_skill, class_name: 'Skill'
  belongs_to :requested_skill, class_name: 'Skill'

  validates :status, presence: true, inclusion: { in: %w[pending accepted rejected completed] }
  validates :message, length: { maximum: 500 }
  validate :sender_cannot_be_receiver

  after_create :create_new_request_notification
  after_update :create_status_change_notification
  after_update :increment_streaks_on_completion

  private

  def sender_cannot_be_receiver
    errors.add(:receiver, "cannot be yourself") if sender_id == receiver_id
  end

  def create_new_request_notification
    Notification.create!(
      user: receiver,
      title: "New Swap Request",
      body: "#{sender.full_name} wants to swap: offered you '#{offered_skill.name}' in exchange for '#{requested_skill.name}'."
    )
  end

  def create_status_change_notification
    if saved_change_to_status?
      case status
      when 'accepted'
        Notification.create!(
          user: sender,
          title: "Swap Request Accepted!",
          body: "#{receiver.full_name} accepted your swap request for '#{offered_skill.name}' and '#{requested_skill.name}'."
        )
      when 'rejected'
        Notification.create!(
          user: sender,
          title: "Swap Request Declined",
          body: "#{receiver.full_name} declined your swap request."
        )
      when 'completed'
        # Notify the other party depending on who marked it completed
        Notification.create!(
          user: sender,
          title: "Swap Completed",
          body: "Your swap with #{receiver.full_name} is marked as completed. You can now leave a review!"
        )
        Notification.create!(
          user: receiver,
          title: "Swap Completed",
          body: "Your swap with #{sender.full_name} is marked as completed. You can now leave a review!"
        )
      end
    end
  end

  def increment_streaks_on_completion
    if saved_change_to_status? && status == 'completed'
      sender.increment!(:learning_streak)
      receiver.increment!(:learning_streak)
    end
  end
end
