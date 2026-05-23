class ChatRoomsController < ApplicationController
  before_action :authenticate_user!

  def index
    @chat_rooms = ChatRoom.where("sender_id = ? OR receiver_id = ?", current_user.id, current_user.id)
                          .includes(:sender, :receiver, :messages)
                          .sort_by { |room| room.messages.last&.created_at || room.created_at }
                          .reverse
  end

  def show
    @chat_room = ChatRoom.find(params[:id])
    
    # Authorize: current user must be in the chat room
    if @chat_room.sender_id == current_user.id || @chat_room.receiver_id == current_user.id
      @messages = @chat_room.messages.includes(:user).order(created_at: :asc)
      @new_message = @chat_room.messages.new

      # Mark other user's messages as seen
      @chat_room.messages.where.not(user_id: current_user.id).where(seen: false).update_all(seen: true)
      
      @other_user = @chat_room.other_user(current_user)
    else
      redirect_to root_path, alert: "Unauthorized access to chat room."
    end
  end

  def create
    receiver = User.find(params[:receiver_id])
    
    # Force min/max for sender/receiver ID sorting to maintain unique pairing
    sender_id = [current_user.id, receiver.id].min
    receiver_id = [current_user.id, receiver.id].max

    @chat_room = ChatRoom.find_or_create_by!(sender_id: sender_id, receiver_id: receiver_id)
    redirect_to chat_room_path(@chat_room)
  end
end
