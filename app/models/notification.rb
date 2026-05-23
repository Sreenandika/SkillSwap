class Notification < ApplicationRecord
  belongs_to :user

  validates :title, presence: true
  validates :body, presence: true

  scope :unread, -> { where(read_status: false) }
  scope :recent, -> { order(created_at: :desc).limit(10) }
end
