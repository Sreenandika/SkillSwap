class Skill < ApplicationRecord
  has_many :user_skills, dependent: :destroy
  has_many :users, through: :user_skills

  validates :name, presence: true
  validates :category, presence: true

  # Predefined categories for UI filtering and icons
  CATEGORIES = {
    'Technology & Programming' => { icon: 'code', color: 'indigo' },
    'Design & Creative' => { icon: 'paint-brush', color: 'purple' },
    'Languages' => { icon: 'language', color: 'pink' },
    'Music & Arts' => { icon: 'music', color: 'rose' },
    'Culinary & Baking' => { icon: 'utensils', color: 'amber' },
    'Business & Marketing' => { icon: 'briefcase', color: 'sky' },
    'Fitness & Health' => { icon: 'heartbeat', color: 'emerald' }
  }.freeze

  def category_icon
    CATEGORIES[category]&.[](:icon) || 'circle'
  end

  def category_color
    CATEGORIES[category]&.[](:color) || 'indigo'
  end
end
