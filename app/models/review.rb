class Review < ApplicationRecord
  belongs_to :reviewer, class_name: 'User'
  belongs_to :reviewed_user, class_name: 'User'

  validates :rating, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 5 }
  validates :comment, length: { maximum: 500 }
  validate :cannot_review_self

  after_save :update_reviewed_user_rating
  after_destroy :update_reviewed_user_rating
  after_create :notify_reviewed_user

  private

  def cannot_review_self
    errors.add(:reviewed_user, "cannot be yourself") if reviewer_id == reviewed_user_id
  end

  def update_reviewed_user_rating
    reviewed_user.recalculate_rating!
  end

  def notify_reviewed_user
    Notification.create!(
      user: reviewed_user,
      title: "New Review Received",
      body: "#{reviewer.full_name} left you a #{rating}-star review: '#{comment.truncate(45)}'."
    )
  end
end
