class SwapRequestsController < ApplicationController
  before_action :authenticate_user!

  def index
    @received_requests = current_user.received_swap_requests.includes(:sender, :offered_skill, :requested_skill).order(created_at: :desc)
    @sent_requests = current_user.sent_swap_requests.includes(:receiver, :offered_skill, :requested_skill).order(created_at: :desc)
  end

  def create
    receiver = User.find(params[:receiver_id])
    
    @swap_request = current_user.sent_swap_requests.new(
      receiver: receiver,
      offered_skill_id: params[:offered_skill_id],
      requested_skill_id: params[:requested_skill_id],
      message: params[:message],
      status: 'pending'
    )

    if @swap_request.save
      redirect_to profile_path(receiver), notice: "Swap request sent successfully!"
    else
      redirect_to profile_path(receiver), alert: @swap_request.errors.full_messages.to_sentence
    end
  end

  def update
    @swap_request = SwapRequest.find(params[:id])
    
    # Authorize: user must be receiver (for accept/reject) or sender/receiver (for completed)
    if @swap_request.receiver == current_user || @swap_request.sender == current_user
      new_status = params[:status]

      if %w[accepted rejected completed].include?(new_status)
        # Prevent unauthorized updates
        if %w[accepted rejected].include?(new_status) && @swap_request.receiver != current_user
          redirect_to swap_requests_path, alert: "Only the recipient can accept or decline this request."
          return
        end

        if @swap_request.update(status: new_status)
          # Automatically create a ChatRoom between sender & receiver when accepted
          if new_status == 'accepted'
            # Try to find or create the chat room
            ChatRoom.find_or_create_by!(
              sender_id: [@swap_request.sender_id, @swap_request.receiver_id].min,
              receiver_id: [@swap_request.sender_id, @swap_request.receiver_id].max
            )
          end

          redirect_to swap_requests_path, notice: "Swap request has been marked as #{new_status}!"
        else
          redirect_to swap_requests_path, alert: "Could not update the swap request status."
        end
      else
        redirect_to swap_requests_path, alert: "Invalid status update."
      end
    else
      redirect_to root_path, alert: "Unauthorized action."
    end
  end
end
