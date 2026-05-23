class CreateUserSkills < ActiveRecord::Migration[8.1]
  def change
    create_table :user_skills do |t|
      t.references :user, null: false, foreign_key: true
      t.references :skill, null: false, foreign_key: true
      t.string :skill_type, null: false # 'teach' or 'learn'

      t.timestamps
    end
    add_index :user_skills, [:user_id, :skill_id, :skill_type], unique: true
  end
end
