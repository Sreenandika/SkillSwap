class HomeController < ApplicationController
  def index
    if user_signed_in?
      redirect_to dashboard_path
    else
      # Stats
      @total_users = User.count
      @total_skills = Skill.count
      @successful_swaps = SwapRequest.where(status: 'completed').count

      # Testimonials (hardcoded realistic data for presentation)
      @testimonials = [
        {
          quote: "I exchanged my Photoshop skills for Spanish classes. In just 2 months, I was speaking conversational Spanish and they were designing their own logos!",
          author: "Elena Rostova",
          role: "Digital Designer",
          avatar_char: "E"
        },
        {
          quote: "SkillSwap is a game-changer. I taught ReactJS and learned how to play acoustic guitar. It felt incredibly natural and I made a great friend too.",
          author: "Julian Vance",
          role: "Software Engineer",
          avatar_char: "J"
        },
        {
          quote: "As a chef, I wanted to learn digital marketing for my bakery. Trade was instant! I taught sourdough baking and got a complete SEO makeover.",
          author: "Clara Dupond",
          role: "Artisanal Baker",
          avatar_char: "C"
        }
      ]
    end
  end

  def about
  end
end
