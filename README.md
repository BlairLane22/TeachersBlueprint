# LessonBlueprint 📚

A comprehensive lesson planning and scheduling platform for educators, built with Ruby on Rails. Create, organize, and schedule lesson plans with an intuitive drag-and-drop calendar interface.

## 📖 About

LessonBlueprint transforms the way educators approach lesson planning and classroom scheduling. Born from the understanding that teachers spend countless hours creating, organizing, and scheduling their curriculum, this platform streamlines the entire process into an intuitive, collaborative experience.

Whether you're a kindergarten teacher planning hands-on activities or a high school educator designing complex project-based learning experiences, LessonBlueprint adapts to your needs. The platform combines powerful lesson creation tools with a visual scheduling system that makes planning feel effortless. Teachers can drag and drop lessons directly onto their calendar, instantly see subject distribution with color-coded organization, and collaborate with colleagues through a shared lesson library.

Built with modern web technologies and designed with educators in mind, LessonBlueprint bridges the gap between traditional lesson planning and digital efficiency. The platform supports multiple curriculum standards, offers flexible subscription tiers, and provides analytics to help teachers understand their planning patterns and optimize their workflow. From individual educators to entire school districts, LessonBlueprint empowers teaching professionals to focus on what matters most: inspiring and educating students.

## 🎯 Project Overview

LessonBlueprint empowers teachers to:
- **Create** detailed lesson plans with multiple templates
- **Organize** lessons by subject, grade level, and curriculum standards
- **Schedule** lessons using a visual drag-and-drop calendar
- **Collaborate** with other educators through sharing and ratings
- **Manage** subscriptions with free and pro tiers

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    LessonBlueprint Platform                 │
├─────────────────────────────────────────────────────────────┤
│  Frontend (Rails Views + Stimulus)                         │
│  ├── Dashboard & Analytics                                  │
│  ├── Lesson Plan Management                                 │
│  ├── Interactive Calendar (Drag & Drop)                     │
│  ├── User Authentication & Profiles                         │
│  └── Subscription & Billing                                 │
├─────────────────────────────────────────────────────────────┤
│  Backend (Ruby on Rails API)                               │
│  ├── User Management & Authentication                       │
│  ├── Lesson Plan CRUD Operations                            │
│  ├── Calendar Scheduling Engine                             │
│  ├── Collaboration & Rating System                          │
│  └── Subscription Management                                │
├─────────────────────────────────────────────────────────────┤
│  Database (PostgreSQL)                                     │
│  ├── Users & Subscriptions                                  │
│  ├── Lesson Plans & Templates                               │
│  ├── Subjects & Grade Levels                                │
│  ├── Schedules & Calendar Events                            │
│  └── Ratings & Collaborations                               │
└─────────────────────────────────────────────────────────────┘
```

## 📁 Project Structure

```
app/
├── controllers/           # Request handling & API endpoints
│   ├── application_controller.rb
│   ├── dashboard_controller.rb
│   ├── lesson_plans_controller.rb
│   ├── calendar_controller.rb
│   ├── users_controller.rb
│   └── subscriptions_controller.rb
├── models/               # Data models & business logic
│   ├── user.rb          # User authentication & profiles
│   ├── lesson_plan.rb   # Core lesson plan model
│   ├── subject.rb       # Academic subjects
│   ├── grade_level.rb   # K-12 grade levels
│   ├── lesson_schedule.rb # Calendar scheduling
│   ├── subscription.rb  # Pro/Free tier management
│   └── rating.rb        # Lesson plan ratings
├── views/               # HTML templates & UI components
│   ├── layouts/         # Application layout & navigation
│   ├── dashboard/       # Analytics & overview pages
│   ├── lesson_plans/    # Lesson creation & management
│   ├── calendar/        # Interactive scheduling interface
│   └── shared/          # Reusable UI components
├── assets/              # Frontend assets
│   ├── stylesheets/     # CSS with component-based organization
│   │   ├── application.css
│   │   ├── dashboard.css
│   │   ├── lesson_plans.css
│   │   └── calendar.css
│   └── javascript/      # Stimulus controllers & interactions
└── services/            # Business logic & external integrations
    ├── lesson_template_service.rb
    ├── curriculum_standards_service.rb
    └── subscription_service.rb

config/
├── routes.rb            # URL routing configuration
├── database.yml         # Database configuration
└── application.rb       # Rails application settings

db/
├── migrate/             # Database schema migrations
├── seeds.rb            # Sample data for development
└── schema.rb           # Current database structure

spec/                   # RSpec test suite
├── models/             # Model unit tests
├── controllers/        # Controller integration tests
├── features/           # End-to-end feature tests
└── factories/          # Test data factories
```

## ✨ Core Features

### 📝 Lesson Plan Management
- **Multiple Templates**: Quick, Standard, Extended, Project-Based
- **Rich Content**: Objectives, materials, activities, assessments
- **Curriculum Standards**: Common Core, state-specific standards
- **Grade Levels**: Kindergarten through Grade 12
- **Subject Organization**: Mathematics, Science, ELA, Social Studies, Art, PE, Technology

### 📅 Interactive Calendar
- **Drag & Drop Scheduling**: Intuitive lesson placement
- **Subject-Based Colors**: Visual organization by academic subject
- **Precise Timing**: Lessons display exact duration (e.g., 10:00-11:30)
- **Real-Time Updates**: No page reloads, instant feedback
- **Day/Week Views**: Flexible calendar navigation

### 👥 Collaboration & Sharing
- **Public Library**: Browse community-shared lesson plans
- **Rating System**: 5-star ratings with comments
- **Collaboration**: Share lessons with specific educators
- **Search & Filter**: Find lessons by subject, grade, or keyword

### 💳 Subscription Management
- **Free Tier**: 5 lessons lifetime limit
- **Pro Tier**: Unlimited lessons and premium features
- **Stripe Integration**: Secure payment processing
- **Usage Analytics**: Track lesson creation and engagement

### 📊 Advanced Analytics & Insights
- **Curriculum Coverage Tracker**: Monitor standards alignment and identify gaps
- **Student Engagement Analytics**: Data-driven insights on lesson effectiveness
- **Time Balance Analytics**: Ensure balanced subject distribution and compliance

## 🛠️ Technical Stack

- **Backend**: Ruby on Rails 8.0
- **Database**: PostgreSQL with ActiveRecord
- **Frontend**: Rails Views + Stimulus.js
- **Styling**: Bootstrap 5 + Custom CSS
- **Authentication**: Devise
- **Payments**: Stripe API
- **Testing**: RSpec with FactoryBot
- **Deployment**: Production-ready Rails configuration

## 🚀 Quick Start

### Prerequisites
- Ruby 3.2+
- PostgreSQL 12+
- Node.js 16+ (for asset compilation)

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/lessonblueprint.git
cd lessonblueprint

# Install dependencies
bundle install
npm install

# Setup database
rails db:create
rails db:migrate
rails db:seed

# Start the server
rails server
```

Visit `http://localhost:3000` to access the application.

### Demo Accounts
- **Free User**: `demo.teacher@example.com` / `password123`
- **Pro User**: `pro.teacher@demo.com` / `password123`

## 🧪 Testing

```bash
# Run the full test suite
bundle exec rspec

# Run specific test types
bundle exec rspec spec/models
bundle exec rspec spec/controllers
bundle exec rspec spec/features
```

## 📊 Key Models & Relationships

```
User
├── has_many :lesson_plans
├── has_many :lesson_schedules
├── has_many :subscriptions
└── has_many :ratings

LessonPlan
├── belongs_to :user
├── belongs_to :subject
├── belongs_to :grade_level
├── has_many :lesson_schedules
└── has_many :ratings

LessonSchedule
├── belongs_to :user
├── belongs_to :lesson_plan
└── validates :scheduled_date, :start_time, :end_time

Subject (7 core subjects)
└── has_many :lesson_plans

GradeLevel (K-12)
└── has_many :lesson_plans
```
