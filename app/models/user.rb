class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one_attached :profile_image

  # Associations
  has_many :user_skills, dependent: :destroy
  has_many :skills, through: :user_skills
  
  has_many :sent_swap_requests, class_name: 'SwapRequest', foreign_key: 'sender_id', dependent: :destroy
  has_many :received_swap_requests, class_name: 'SwapRequest', foreign_key: 'receiver_id', dependent: :destroy
  
  has_many :reviews_written, class_name: 'Review', foreign_key: 'reviewer_id', dependent: :destroy
  has_many :reviews_received, class_name: 'Review', foreign_key: 'reviewed_user_id', dependent: :destroy
  
  has_many :notifications, dependent: :destroy
  has_many :bookmarks, dependent: :destroy
  has_many :bookmarked_users, through: :bookmarks, source: :bookmarked_user

  # Validations
  validates :full_name, presence: true
  validates :username, presence: true, uniqueness: { case_sensitive: false }, 
            format: { with: /\A[a-zA-Z0-9_]+\z/, message: "only allows letters, numbers, and underscores" }
  validates :bio, length: { maximum: 500 }

  # Helper methods
  def teach_skills
    skills.where(user_skills: { skill_type: 'teach' })
  end

  def learn_skills
    skills.where(user_skills: { skill_type: 'learn' })
  end

  def recalculate_rating!
    if reviews_received.any?
      update!(rating: reviews_received.average(:rating).to_f.round(1))
    else
      update!(rating: 5.0)
    end
  end

  def online?
    last_seen_at.present? && last_seen_at > 5.minutes.ago
  end

  def profile_completion_percentage
    percentage = 0
    percentage += 20 if full_name.present?
    percentage += 20 if username.present?
    percentage += 20 if bio.present?
    percentage += 10 if location.present?
    percentage += 10 if profile_image.attached?
    percentage += 10 if teach_skills.any?
    percentage += 10 if learn_skills.any?
    percentage
  end

  def achievement_badges
    badges = []
    
    # Completed swaps count
    completed_swaps = SwapRequest.where(sender_id: id).or(SwapRequest.where(receiver_id: id)).where(status: 'completed').count
    if completed_swaps >= 10
      badges << { name: "Swap Master", icon: "🏆", desc: "Completed 10+ swaps" }
    elsif completed_swaps >= 5
      badges << { name: "Active Swapper", icon: "⭐", desc: "Completed 5+ swaps" }
    elsif completed_swaps >= 1
      badges << { name: "First Exchange", icon: "🌱", desc: "Completed 1st swap" }
    end

    # Streak badges
    if learning_streak >= 7
      badges << { name: "Streak Legend", icon: "🔥", desc: "7+ day streak" }
    elsif learning_streak >= 3
      badges << { name: "Dedicated", icon: "⚡", desc: "3+ day streak" }
    end

    # Rating badge
    if rating >= 4.8 && reviews_received.count >= 3
      badges << { name: "Top Educator", icon: "🎓", desc: "Rating of 4.8+ with 3+ reviews" }
    end

    # Welcome badge
    badges << { name: "Explorer", icon: "🎒", desc: "Joined SkillSwap family" }

    badges
  end

  # Skill matching suggestions
  def matches
    # We want to find users who teach what this user wants to learn, AND want to learn what this user teaches.
    # User A teaches what User B wants to learn, AND User B teaches what User A wants to learn.
    my_teaches = teach_skills.pluck(:id)
    my_learns = learn_skills.pluck(:id)

    return User.none if my_teaches.empty? && my_learns.empty?

    # Find users who:
    # 1. Teach something I want to learn (their user_skills.skill_type = 'teach' AND user_skills.skill_id in my_learns)
    # OR
    # 2. Learn something I teach (their user_skills.skill_type = 'learn' AND user_skills.skill_id in my_teaches)
    matching_users = User.where.not(id: id)
                         .joins(:user_skills)
                         .where(
                           "(user_skills.skill_type = 'teach' AND user_skills.skill_id IN (?)) OR (user_skills.skill_type = 'learn' AND user_skills.skill_id IN (?))",
                           my_learns, my_teaches
                         ).distinct

    # Let's map them to calculate match percentage
    matching_users.map do |other_user|
      other_teaches = other_user.teach_skills.pluck(:id)
      other_learns = other_user.learn_skills.pluck(:id)

      # Mutual fit:
      # How many of other_user's teaches are in my learns?
      give_match = (other_teaches & my_learns).count > 0
      # How many of other_user's learns are in my teaches?
      take_match = (other_learns & my_teaches).count > 0

      percentage = 0
      percentage += 50 if give_match
      percentage += 50 if take_match

      # Partial match logic (if no mutual direct fit, but they have shared interests):
      if percentage == 0
        shared_interests = (other_teaches & my_teaches).count + (other_learns & my_learns).count
        percentage = [shared_interests * 15, 45].min
      end

      # We inject dynamic match details
      {
        user: other_user,
        match_percentage: percentage,
        shared_teach: other_user.teach_skills.where(id: my_learns),
        shared_learn: other_user.learn_skills.where(id: my_teaches)
      }
    end.sort_by { |m| -m[:match_percentage] }
  end
end
