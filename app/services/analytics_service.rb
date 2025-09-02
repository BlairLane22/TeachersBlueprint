class AnalyticsService
  def initialize(user)
    @user = user
  end

  # Curriculum Coverage Analytics
  def curriculum_coverage_by_subject
    # Only show subjects that the user actually teaches (has lesson plans for)
    subjects = Subject.joins(:lesson_plans)
                     .where(lesson_plans: { user: @user })
                     .distinct
    coverage_data = {}

    subjects.each do |subject|
      total_standards = CurriculumStandard.joins(:grade_level)
                                         .where(subject: subject)
                                         .where(grade_levels: { level: grade_levels_taught })
                                         .count

      covered_standards = CurriculumStandard.joins(:grade_level)
                                           .where(subject: subject)
                                           .where(grade_levels: { level: grade_levels_taught })
                                           .covered_by_user(@user)
                                           .count

      percentage = total_standards > 0 ? (covered_standards.to_f / total_standards * 100).round(1) : 0

      coverage_data[subject.name] = {
        total: total_standards,
        covered: covered_standards,
        percentage: percentage,
        status: coverage_status(percentage)
      }
    end

    coverage_data
  end

  def standards_by_coverage_status
    all_standards = CurriculumStandard.joins(:grade_level)
                                     .where(grade_levels: { level: grade_levels_taught })
                                     .includes(:subject, :grade_level)

    {
      fully_covered: all_standards.select { |s| s.is_covered_by_user?(@user) },
      partially_covered: all_standards.select { |s| 
        coverage = s.coverage_percentage_for_user(@user)
        coverage > 0 && coverage < 100
      },
      not_covered: all_standards.reject { |s| s.coverage_percentage_for_user(@user) > 0 }
    }
  end

  # Student Engagement Analytics
  def engagement_trends(weeks: 8)
    LessonReflection.joins(lesson_schedule: :user)
                   .where(users: { id: @user.id })
                   .where('lesson_schedules.scheduled_date >= ?', weeks.weeks.ago)
                   .joins(:lesson_schedule)
                   .group("DATE_TRUNC('week', lesson_schedules.scheduled_date)")
                   .average(:engagement_score)
                   .transform_keys { |date| date.strftime('%Y-W%U') }
  end

  def engagement_by_subject
    LessonReflection.joins(lesson_schedule: [:user, { lesson_plan: :subject }])
                   .where(users: { id: @user.id })
                   .group('subjects.name')
                   .average(:engagement_score)
                   .transform_values { |score| score.round(1) }
  end

  def top_engaging_lessons(limit: 5)
    LessonReflection.joins(lesson_schedule: [:user, :lesson_plan])
                   .where(users: { id: @user.id })
                   .includes(lesson_schedule: { lesson_plan: [:subject, :grade_level] })
                   .order(engagement_score: :desc)
                   .limit(limit)
                   .map do |reflection|
      {
        lesson: reflection.lesson_schedule.lesson_plan,
        engagement_score: reflection.engagement_score,
        participation_level: reflection.participation_level,
        notes: reflection.notes,
        taught_date: reflection.lesson_schedule.scheduled_date
      }
    end
  end

  def engagement_distribution
    reflections = LessonReflection.joins(lesson_schedule: :user)
                                 .where(users: { id: @user.id })

    total = reflections.count
    return {} if total == 0

    {
      high: (reflections.high_engagement.count.to_f / total * 100).round(1),
      medium: (reflections.where(engagement_score: 3).count.to_f / total * 100).round(1),
      low: (reflections.low_engagement.count.to_f / total * 100).round(1)
    }
  end

  # Time Balance Analytics
  def time_balance_by_subject(date_range: 4.weeks.ago..Date.current)
    schedules = @user.lesson_schedules
                    .joins(lesson_plan: :subject)
                    .where(scheduled_date: date_range)
                    .includes(lesson_plan: :subject)

    total_minutes = schedules.sum(&:duration_minutes)
    return {} if total_minutes == 0

    subject_time = schedules.group_by { |s| s.lesson_plan.subject.name }
                           .transform_values { |lessons| lessons.sum(&:duration_minutes) }

    subject_time.transform_values do |minutes|
      {
        minutes: minutes,
        hours: (minutes / 60.0).round(1),
        percentage: (minutes.to_f / total_minutes * 100).round(1)
      }
    end
  end

  def weekly_time_distribution(weeks: 4)
    start_date = weeks.weeks.ago.beginning_of_week
    end_date = Date.current.end_of_week

    @user.lesson_schedules
         .joins(lesson_plan: :subject)
         .where(scheduled_date: start_date..end_date)
         .group("DATE_TRUNC('week', scheduled_date)", 'subjects.name')
         .sum('EXTRACT(EPOCH FROM (end_time - start_time)) / 60')
         .transform_keys { |week, subject| [week.strftime('%Y-W%U'), subject] }
  end

  def subject_balance_goals
    # Default recommended time distribution (can be customized per user)
    {
      'Mathematics' => 25,
      'English Language Arts' => 25,
      'Science' => 20,
      'Social Studies' => 15,
      'Art' => 5,
      'Physical Education' => 5,
      'Technology' => 5
    }
  end

  def time_balance_vs_goals(date_range: 4.weeks.ago..Date.current)
    actual_balance = time_balance_by_subject(date_range: date_range)
    goals = subject_balance_goals

    goals.map do |subject, goal_percentage|
      actual = actual_balance[subject]&.dig(:percentage) || 0
      
      {
        subject: subject,
        goal: goal_percentage,
        actual: actual,
        difference: actual - goal_percentage,
        status: balance_status(actual, goal_percentage)
      }
    end
  end

  private

  def grade_levels_taught
    @user.lesson_plans.joins(:grade_level).distinct.pluck('grade_levels.level')
  end

  def coverage_status(percentage)
    case percentage
    when 0 then 'not_covered'
    when 1...100 then 'partially_covered'
    when 100 then 'fully_covered'
    else 'not_covered'
    end
  end

  def balance_status(actual, goal)
    difference = (actual - goal).abs
    
    case difference
    when 0..5 then 'on_target'
    when 5..15 then 'slightly_off'
    else 'significantly_off'
    end
  end
end
