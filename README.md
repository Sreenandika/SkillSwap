# SkillSwap - Exchange Skills, Learn Anything

SkillSwap is a beautiful, modern, full-stack web application built using **Ruby on Rails** and **SQLite** where users trade knowledge and learning sessions instead of money. (Example: teaching Photoshop in exchange for learning Acoustic Guitar!).

The project is designed to run successfully with absolute minimal manual configuration. It works immediately out-of-the-box using Rails' default SQLite setup.

---

## Technical Stack
- **Frontend**: Responsive Tailwind CSS, Hotwire/Turbo Streams (Action Cable integration), Outfit & Inter Google Fonts, HTML5 Semantic layout.
- **Backend**: Ruby on Rails (MVC architecture), RESTful routing, custom Active Record validations.
- **Database**: SQLite3, relational indices, cascade deletions, and custom foreign key triggers.
- **Authentication**: Devise (with customized registration overrides for profiles).
- **Pagination**: Kaminari.
- **Asset pipeline**: Propshaft and tailwindcss-rails (standalone executable compilation).

---

## Premium Features
1. **Interactive Dashboard**: Features welcome modules, pending swap lists, unread message badges, community event feeds, and hot skills.
2. **Dynamic Matching Engine**: Compares users' teach and learn inventories to compute mutual fit percentages (0% - 100%) and suggests partners.
3. **Real-time Live Chat**: Powered by Hotwire and Action Cable. A dynamic browser-side stylesheet engine aligns messages seamlessly without invoking server-side Devise state errors during websocket rendering.
4. **Star Review & Evaluation System**: Interactive star ratings (1-5) and feedback forms that dynamically recalculate the recipient's average score.
5. **Interactive Profile Gauge**: SVG radial dial tracking profile setup completeness.
6. **Persistence Theme Toggle**: Smooth light/dark mode switch preserved in localStorage.
7. **Action Notification Tray**: Slide-in toast alerts mapped to Rails flashes and dropdown bell trays for new proposals, reviews, and messaging alerts.
8. **Moderated Admin Console**: Analytical dashboards, user listings (with admin toggles and account purges), and review moderation panels.

---

## Folder Structure
```
skillswap/
├── app/
│   ├── assets/
│   │   ├── stylesheets/          # Custom css layouts
│   │   └── tailwind/             # Tailwind utility frameworks
│   ├── controllers/
│   │   ├── admin/                # Moderation endpoints
│   │   ├── users/                # Devise overrides
│   │   └── application_controller.rb
│   ├── javascript/
│   │   ├── controllers/          # Stimulus components
│   │   └── application.js
│   ├── models/                   # 9 ActiveRecord model associations
│   └── views/
│       ├── admin/                # Moderator dashboards
│       ├── chat_rooms/           # Live chat windows
│       ├── devise/               # Authentication sheets
│       ├── layouts/              # Gobal layout templates
│       ├── messages/             # Chat bubbles
│       ├── notifications/        # Activity logs
│       ├── profiles/             # User settings & badges
│       └── swap_requests/        # Swap grids
├── config/
│   ├── initializers/             # Devise & active storage
│   ├── importmap.rb              # ESM pins
│   └── routes.rb                 # RESTful maps
├── db/
│   ├── migrate/                  # Custom db migrations
│   └── seeds.rb                  # Multi-user mock seeds
├── test/                         # Unit & integration test suites
└── Gemfile                       # Devise, kaminari, tailwind, sqlite3
```

---

## Getting Started / Installation Steps

Follow these simple commands in your shell to get the project running locally:

### 1. Install Dependencies
Installs the required Ruby gems including Devise, Kaminari, Bcrypt, and Tailwind:
```bash
bundle install
```

### 2. Configure Database Migrations
Generates local database schemas:
```bash
rails db:migrate
```

### 3. Load Seeding Records
Loads realistic seed accounts (`admin@skillswap.com` with password `password`, plus 5 other swappers with historical chats, reviews, and proposals):
```bash
rails db:seed
```

### 4. Start the Web Server
Launch the Rails development server:
```bash
rails server
```

Visit the application at: **[http://localhost:3000](http://localhost:3000)**

---

## Running the Tests
To execute all model validations and controller integration tests, run:
```bash
rails db:test:prepare
rails test
```
All tests should pass successfully (**8 runs, 22 assertions, 0 failures, 0 errors, 0 skips**).
