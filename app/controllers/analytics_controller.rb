class AnalyticsController < ApplicationController
  before_action :authenticate_user!
  before_action :initialize_analytics_service

  def index
    @curriculum_coverage = @analytics.curriculum_coverage_by_subject
    @engagement_trends = @analytics.engagement_trends(weeks: 4)
    @time_balance = @analytics.time_balance_by_subject
    @engagement_average = LessonReflection.average_engagement_for_user(current_user)

    # Summary stats for dashboard
    @total_lessons_taught = current_user.lesson_schedules.taught.count
    @total_standards_covered = CurriculumStandard.covered_by_user(current_user).count
    @this_week_lessons = current_user.lesson_schedules
                                   .where(scheduled_date: Date.current.beginning_of_week..Date.current.end_of_week)
                                   .count
  end

  def curriculum_coverage
    @coverage_by_subject = @analytics.curriculum_coverage_by_subject
    @standards_by_status = @analytics.standards_by_coverage_status
    @subjects = Subject.all
    @grade_levels = GradeLevel.where(level: grade_levels_taught)
  end

  def engagement_analytics
    @engagement_trends = @analytics.engagement_trends(weeks: 8)
    @engagement_by_subject = @analytics.engagement_by_subject
    @top_lessons = @analytics.top_engaging_lessons(limit: 10)
    @engagement_distribution = @analytics.engagement_distribution
    @average_engagement = LessonReflection.average_engagement_for_user(current_user)

    # Recent reflections for quick review
    @recent_reflections = LessonReflection.joins(lesson_schedule: :user)
                                         .where(users: { id: current_user.id })
                                         .includes(lesson_schedule: { lesson_plan: [:subject, :grade_level] })
                                         .order('lesson_schedules.scheduled_date DESC')
                                         .limit(5)
  end

  def time_balance
    @time_balance = @analytics.time_balance_by_subject
    @weekly_distribution = @analytics.weekly_time_distribution(weeks: 4)
    @balance_vs_goals = @analytics.time_balance_vs_goals
    @subject_goals = @analytics.subject_balance_goals

    # Time range options
    @date_ranges = {
      'Last 4 weeks' => 4.weeks.ago..Date.current,
      'Last 8 weeks' => 8.weeks.ago..Date.current,
      'This semester' => 16.weeks.ago..Date.current,
      'This school year' => 36.weeks.ago..Date.current
    }

    @selected_range = params[:range] || 'Last 4 weeks'
    if @date_ranges[@selected_range]
      @time_balance = @analytics.time_balance_by_subject(date_range: @date_ranges[@selected_range])
      @balance_vs_goals = @analytics.time_balance_vs_goals(date_range: @date_ranges[@selected_range])
    end
  end

  private

  def initialize_analytics_service
    @analytics = AnalyticsService.new(current_user)
  end

  def grade_levels_taught
    current_user.lesson_plans.joins(:grade_level).distinct.pluck('grade_levels.level')
  end
end
