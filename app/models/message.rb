class Message < ApplicationRecord
  belongs_to :chat_room
  belongs_to :user

  validates :content, presence: true, length: { maximum: 1000 }

  # Real-time message broadcasting using Hotwire/Turbo Streams
  after_create_commit -> {
    broadcast_append_to(
      chat_room,
      target: "messages-container-#{chat_room.id}",
      partial: "messages/message",
      locals: { message: self }
    )
  }

  after_create_commit :notify_recipient

  private

  def notify_recipient
    recipient = chat_room.other_user(user)
    Notification.create!(
      user: recipient,
      title: "New Message",
      body: "You received a new message from #{user.full_name}: '#{content.truncate(40)}'."
    )
  end
end
