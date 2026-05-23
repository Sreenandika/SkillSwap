class UserSkill < ApplicationRecord
  belongs_to :user
  belongs_to :skill

  validates :skill_type, presence: true, inclusion: { in: %w[teach learn] }
  validates :skill_id, uniqueness: { scope: [:user_id, :skill_type], message: "has already been added for this skill type" }
end
