class BookmarksController < ApplicationController
  before_action :authenticate_user!

  def create
    bookmarked_user = User.find(params[:bookmarked_user_id])
    bookmark = current_user.bookmarks.new(bookmarked_user: bookmarked_user)

    if bookmark.save
      redirect_back fallback_location: profile_path(bookmarked_user), notice: "#{bookmarked_user.full_name} has been added to your bookmarks."
    else
      redirect_back fallback_location: profile_path(bookmarked_user), alert: bookmark.errors.full_messages.to_sentence
    end
  end

  def destroy
    bookmark = current_user.bookmarks.find(params[:id])
    bookmarked_user = bookmark.bookmarked_user
    bookmark.destroy

    redirect_back fallback_location: profile_path(bookmarked_user), notice: "#{bookmarked_user.full_name} has been removed from your bookmarks."
  end
end
