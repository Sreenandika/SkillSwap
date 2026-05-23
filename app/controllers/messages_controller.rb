class MessagesController < ApplicationController
  before_action :authenticate_user!

  def create
    @chat_room = ChatRoom.find(params[:chat_room_id])
    
    # Authorize: user must be part of the chat room
    if @chat_room.sender_id == current_user.id || @chat_room.receiver_id == current_user.id
      @message = @chat_room.messages.new(message_params)
      @message.user = current_user

      if @message.save
        respond_to do |format|
          format.turbo_stream
          format.html { redirect_to chat_room_path(@chat_room) }
        end
      else
        redirect_to chat_room_path(@chat_room), alert: "Message could not be sent."
      end
    else
      redirect_to root_path, alert: "Unauthorized action."
    end
  end

  private

  def message_params
    params.require(:message).permit(:content)
  end
end
