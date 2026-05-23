# Clear existing database records
puts "Cleaning database..."
Notification.destroy_all
Review.destroy_all
Message.destroy_all
ChatRoom.destroy_all
SwapRequest.destroy_all
UserSkill.destroy_all
Skill.destroy_all
User.destroy_all

puts "Seeding data..."

# 1. Create Predefined Skills
skills_data = [
  # Tech
  { name: "Ruby on Rails Development", category: "Technology & Programming" },
  { name: "ReactJS Frontend Web", category: "Technology & Programming" },
  { name: "Digital Marketing & SEO", category: "Business & Marketing" },
  # Creative
  { name: "Photoshop Editing", category: "Design & Creative" },
  { name: "Lightroom Photography", category: "Design & Creative" },
  # Music
  { name: "Acoustic Guitar Basics", category: "Music & Arts" },
  { name: "Piano Basics", category: "Music & Arts" },
  # Languages
  { name: "Spanish Conversation", category: "Languages" },
  { name: "French Basics", category: "Languages" },
  # Culinary
  { name: "Sourdough Bread Baking", category: "Culinary & Baking" },
  { name: "Gourmet French Cooking", category: "Culinary & Baking" },
  # Fitness
  { name: "HIIT Workout Training", category: "Fitness & Health" },
  { name: "Yoga & Meditation", category: "Fitness & Health" }
]

skills = {}
skills_data.each do |s|
  skills[s[:name]] = Skill.create!(s)
end
puts "Created #{Skill.count} core skills."

# 2. Create Users
# Admin User
admin = User.create!(
  full_name: "Alexander Administrator",
  username: "alex_admin",
  email: "admin@skillswap.com",
  password: "password",
  password_confirmation: "password",
  admin: true,
  bio: "System Administrator and skill exchange moderator. Let's make learning collaborative!",
  location: "Silicon Valley, CA"
)

# Elena Rostova
elena = User.create!(
  full_name: "Elena Rostova",
  username: "elena_r",
  email: "elena@skillswap.com",
  password: "password",
  password_confirmation: "password",
  bio: "Digital designer specializing in vector illustrations, brand identity, and Photoshop instruction. I'd love to learn acoustic guitar to play in local cafés!",
  location: "Paris, France",
  learning_streak: 5
)

# Julian Vance
julian = User.create!(
  full_name: "Julian Vance",
  username: "julian_v",
  email: "julian@skillswap.com",
  password: "password",
  password_confirmation: "password",
  bio: "Full-stack software developer. Teaching Ruby on Rails, Git, and ReactJS. Always curious about gourmet culinary arts, especially sourdough baking.",
  location: "Seattle, WA",
  learning_streak: 8
)

# Clara Dupond
clara = User.create!(
  full_name: "Clara Dupond",
  username: "clara_d",
  email: "clara@skillswap.com",
  password: "password",
  password_confirmation: "password",
  bio: "Professional chef and pastry designer teaching traditional sourdough baking and French culinary arts. Eager to master digital marketing and SEO tools to grow my catering brand.",
  location: "Montreal, Canada",
  learning_streak: 3
)

# Marcus Aurelius
marcus = User.create!(
  full_name: "Marcus Aurelius",
  username: "marcus_a",
  email: "marcus@skillswap.com",
  password: "password",
  password_confirmation: "password",
  bio: "Certified fitness coach teaching high-intensity interval training (HIIT), bodyweight calisthenics, and nutrition habits. Passionate about learning conversational Spanish.",
  location: "Rome, Italy",
  learning_streak: 2
)

# Sofia Martinez
sofia = User.create!(
  full_name: "Sofia Martinez",
  username: "sofia_m",
  email: "sofia@skillswap.com",
  password: "password",
  password_confirmation: "password",
  bio: "Native Spanish school teacher offering custom dialogue classes and business vocabulary. Looking to pick up Lightroom photo editing and travel photography hacks.",
  location: "Madrid, Spain",
  learning_streak: 6
)

puts "Created #{User.count} users (including 1 Admin)."

# 3. Associate Users with Skills (UserSkill join)
# Elena: teaches Photoshop & Lightroom, wants Guitar
UserSkill.create!(user: elena, skill: skills["Photoshop Editing"], skill_type: "teach")
UserSkill.create!(user: elena, skill: skills["Lightroom Photography"], skill_type: "teach")
UserSkill.create!(user: elena, skill: skills["Acoustic Guitar Basics"], skill_type: "learn")

# Julian: teaches Rails & React, wants Sourdough
UserSkill.create!(user: julian, skill: skills["Ruby on Rails Development"], skill_type: "teach")
UserSkill.create!(user: julian, skill: skills["ReactJS Frontend Web"], skill_type: "teach")
UserSkill.create!(user: julian, skill: skills["Sourdough Bread Baking"], skill_type: "learn")

# Clara: teaches Sourdough & French Cooking, wants SEO
UserSkill.create!(user: clara, skill: skills["Sourdough Bread Baking"], skill_type: "teach")
UserSkill.create!(user: clara, skill: skills["Gourmet French Cooking"], skill_type: "teach")
UserSkill.create!(user: clara, skill: skills["Digital Marketing & SEO"], skill_type: "learn")

# Marcus: teaches HIIT, wants Spanish
UserSkill.create!(user: marcus, skill: skills["HIIT Workout Training"], skill_type: "teach")
UserSkill.create!(user: marcus, skill: skills["Spanish Conversation"], skill_type: "learn")

# Sofia: teaches Spanish, wants Lightroom
UserSkill.create!(user: sofia, skill: skills["Spanish Conversation"], skill_type: "teach")
UserSkill.create!(user: sofia, skill: skills["Lightroom Photography"], skill_type: "learn")

puts "Associated skills with users."

# 4. Create Swap Requests
# Active/Completed Swap: Elena and Sofia swapped Photoshop/Lightroom/Spanish
swap_completed = SwapRequest.create!(
  sender: elena,
  receiver: sofia,
  offered_skill: skills["Lightroom Photography"],
  requested_skill: skills["Spanish Conversation"],
  status: "completed",
  message: "Hi Sofia! I see you want to learn Lightroom photography editing, and I would love to practice my conversational Spanish. Shall we trade?"
)

# Accepted Swap (Creates Chat): Julian and Clara swapped Rails/Sourdough
swap_accepted = SwapRequest.create!(
  sender: julian,
  receiver: clara,
  offered_skill: skills["Ruby on Rails Development"],
  requested_skill: skills["Sourdough Bread Baking"],
  status: "accepted",
  message: "Hello Clara! I can help you build your website using Ruby on Rails if you can teach me the secrets of perfect sourdough bread!"
)

# Pending Swap: Marcus wants Spanish from Sofia
swap_pending = SwapRequest.create!(
  sender: marcus,
  receiver: sofia,
  offered_skill: skills["HIIT Workout Training"],
  requested_skill: skills["Spanish Conversation"],
  status: "pending",
  message: "Hola Sofia! I am a personal trainer and can build you a custom home HIIT workout schedule. I'd love to learn Spanish in return."
)

puts "Created swap requests."

# 5. Create Chat Rooms & Messages
# Accepted swap automatically creates a ChatRoom. Let's create it and seed conversation.
room_sender_id = [julian.id, clara.id].min
room_receiver_id = [julian.id, clara.id].max
chat_room = ChatRoom.find_or_create_by!(sender_id: room_sender_id, receiver_id: room_receiver_id)

Message.create!(chat_room: chat_room, user: julian, content: "Hi Clara! Thanks for accepting my swap request. I'm really excited to learn baking.")
Message.create!(chat_room: chat_room, user: clara, content: "Hi Julian! The pleasure is mine. Sourdough baking is a beautiful art, and I really need a nice website!")
Message.create!(chat_room: chat_room, user: julian, content: "Sounds great! Do you want to schedule our first video call this weekend?")
Message.create!(chat_room: chat_room, user: clara, content: "Yes, Saturday morning works perfectly for me. Let's touch base then!")

# Completed swap chat
room_sender_id_2 = [elena.id, sofia.id].min
room_receiver_id_2 = [elena.id, sofia.id].max
chat_room_2 = ChatRoom.find_or_create_by!(sender_id: room_sender_id_2, receiver_id: room_receiver_id_2)

Message.create!(chat_room: chat_room_2, user: elena, content: "Thanks for the Spanish lesson yesterday, Sofia! It was super helpful.")
Message.create!(chat_room: chat_room_2, user: sofia, content: "You did wonderfully! And thank you for showing me how to handle shadows in Lightroom.")

puts "Created chat rooms and messages."

# 6. Create Reviews
# Elena reviews Sofia
Review.create!(
  reviewer: elena,
  reviewed_user: sofia,
  rating: 5,
  comment: "Sofia is an exceptional Spanish teacher! Her patience and conversational examples made me feel incredibly comfortable. Highly recommended!"
)
sofia.recalculate_rating!

# Sofia reviews Elena
Review.create!(
  reviewer: sofia,
  reviewed_user: elena,
  rating: 5,
  comment: "Elena is a creative genius. She taught me Lightroom concepts very clearly, and now my travel photos look professional!"
)
elena.recalculate_rating!

puts "Created user reviews."

# 7. Create Notifications
Notification.create!(
  user: elena,
  title: "Welcome to SkillSwap!",
  body: "Start exploring skills, add your abilities, and find people to trade with!"
)

Notification.create!(
  user: sofia,
  title: "New Review Received",
  body: "Elena Rostova left you a 5-star review: 'Sofia is an exceptional Spanish teacher...'"
)

Notification.create!(
  user: clara,
  title: "Swap Request Accepted!",
  body: "Julian Vance accepted your sourdough and website development exchange proposal."
)

puts "Created initial notification feeds."
puts "Database successfully seeded! Ready to learn!"
