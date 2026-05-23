class ChatRoom < ApplicationRecord
  belongs_to :sender, class_name: 'User'
  belongs_to :receiver, class_name: 'User'
  has_many :messages, dependent: :destroy

  validates :sender_id, uniqueness: { scope: :receiver_id, message: "chat already exists between these users" }

  def other_user(user)
    user.id == sender_id ? receiver : sender
  end

  def last_message
    messages.order(created_at: :desc).first
  end

  def unread_messages_count(user)
    messages.where(seen: false).where.not(user_id: user.id).count
  end
end
