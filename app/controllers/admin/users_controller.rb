class Admin::UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_admin!

  def index
    @users = User.order(created_at: :desc).page(params[:page]).per(20)
  end

  def destroy
    user = User.find(params[:id])
    if user == current_user
      redirect_to admin_path, alert: "You cannot delete your own administrator account."
    else
      user.destroy
      redirect_to admin_path, notice: "User #{user.full_name} has been deleted successfully."
    end
  end

  def toggle_admin
    user = User.find(params[:id])
    if user == current_user
      redirect_to admin_path, alert: "You cannot revoke your own administrator privileges."
    else
      user.update(admin: !user.admin)
      redirect_to admin_path, notice: "Administrator status updated for #{user.full_name}."
    end
  end

  private

  def ensure_admin!
    unless current_user.admin?
      redirect_to root_path, alert: "Access denied."
    end
  end
end
