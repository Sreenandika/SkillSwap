class NotificationsController < ApplicationController
  before_action :authenticate_user!

  def index
    @notifications = current_user.notifications.order(created_at: :desc).page(params[:page]).per(15)
  end

  def mark_as_read
    notification = current_user.notifications.find(params[:id])
    notification.update(read_status: true)

    respond_to do |format|
      format.html { redirect_back fallback_location: notifications_path, notice: "Notification marked as read." }
      format.json { head :no_content }
    end
  end

  def mark_all_as_read
    current_user.notifications.where(read_status: false).update_all(read_status: true)
    redirect_back fallback_location: notifications_path, notice: "All notifications marked as read."
  end
end
