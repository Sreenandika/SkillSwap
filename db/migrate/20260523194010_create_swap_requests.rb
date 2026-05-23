class CreateSwapRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :swap_requests do |t|
      t.references :sender, null: false, foreign_key: { to_table: :users }
      t.references :receiver, null: false, foreign_key: { to_table: :users }
      t.references :offered_skill, null: false, foreign_key: { to_table: :skills }
      t.references :requested_skill, null: false, foreign_key: { to_table: :skills }
      t.text :message
      t.string :status, null: false, default: 'pending' # pending, accepted, rejected, completed

      t.timestamps
    end
  end
end
