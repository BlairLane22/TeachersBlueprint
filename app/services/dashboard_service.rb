class DashboardService
  attr_reader :user

  def initialize(user)
    @user = user
  end

  def dashboard_data
    {
      stats: user.dashboard_stats,
      recent_lessons: user.lesson_plans.recent.limit(5).includes(:subject, :grade_level),
      recent_activity: build_recent_activity,
      quick_actions: build_quick_actions,
      notifications: user.notifications.unread.recent.limit(5),
      unread_count: user.notifications.unread.count,
      usage_progress: calculate_usage_progress
    }
  end

  def build_recent_activity
    activities = []

    # Recent lesson plans
    user.lesson_plans.recent.limit(3).each do |lesson|
      activities << {
        type: 'lesson_created',
        title: "Created lesson plan: #{lesson.title}",
        time: lesson.created_at,
        icon: 'fas fa-plus-circle',
        color: 'success'
      }
    end

    # Recent ratings received
    Rating.joins(:lesson_plan)
          .where(lesson_plans: { user_id: user.id })
          .order(created_at: :desc)
          .limit(2)
          .each do |rating|
      activities << {
        type: 'lesson_rated',
        title: "Received #{rating.score}-star rating on \"#{rating.lesson_plan.title}\"",
        time: rating.created_at,
        icon: 'fas fa-star',
        color: 'warning'
      }
    end

    activities.sort_by { |a| a[:time] }.reverse.first(5)
  end

  def build_quick_actions
    [
      {
        title: 'Create Lesson Plan',
        description: 'Start building a new AI-powered lesson plan',
        url: Rails.application.routes.url_helpers.new_lesson_plan_path,
        icon: 'fas fa-plus-circle',
        color: 'primary'
      },
      {
        title: 'My Lesson Plans',
        description: 'View and manage your lesson plans',
        url: Rails.application.routes.url_helpers.lesson_plans_path,
        icon: 'fas fa-book-open',
        color: 'success'
      }
    ]
  end

  def calculate_usage_progress
    return nil unless user.subscription_plan == 'free'
    
    current_count = user.lesson_plans.count
    limit = 5 # Free plan limit

    {
      current: current_count,
      limit: limit,
      percentage: (current_count.to_f / limit * 100).round
    }
  end

  def profile_data
    user.profile_stats
  end

  def build_activity_feed
    activities = []

    # Lesson plan activities
    user.lesson_plans.recent.each do |lesson|
      activities << {
        type: 'lesson_created',
        title: "Created \"#{lesson.title}\"",
        description: "New lesson plan for #{lesson.subject.name}",
        time: lesson.created_at,
        icon: 'fas fa-plus-circle',
        color: 'success'
      }
    end

    activities.sort_by { |a| a[:time] }.reverse
  end

  def filter_activities(activities, filter)
    return activities if filter.blank?
    activities.select { |activity| activity[:type] == filter }
  end
end
