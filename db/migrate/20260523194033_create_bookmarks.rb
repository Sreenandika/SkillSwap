class CreateBookmarks < ActiveRecord::Migration[8.1]
  def change
    create_table :bookmarks do |t|
      t.references :user, null: false, foreign_key: true
      t.references :bookmarked_user, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
    add_index :bookmarks, [:user_id, :bookmarked_user_id], unique: true
  end
end
