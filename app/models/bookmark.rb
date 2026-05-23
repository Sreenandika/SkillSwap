class Bookmark < ApplicationRecord
  belongs_to :user
  belongs_to :bookmarked_user, class_name: 'User'

  validates :bookmarked_user_id, uniqueness: { scope: :user_id, message: "is already bookmarked" }
  validate :cannot_bookmark_self

  private

  def cannot_bookmark_self
    errors.add(:bookmarked_user, "cannot be yourself") if user_id == bookmarked_user_id
  end
end
