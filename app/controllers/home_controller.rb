class HomeController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index, :pricing]
  
  def index
    if user_signed_in?
      redirect_to dashboard_path
    else
      @featured_lessons = LessonPlan.published
                                   .includes(:subject, :grade_level, :user, :ratings)
                                   .left_joins(:ratings)
                                   .group('lesson_plans.id')
                                   .order(Arel.sql('AVG(ratings.score) DESC NULLS LAST, lesson_plans.created_at DESC'))
                                   .limit(6)
      
      @total_lessons = LessonPlan.published.count
      @total_teachers = User.teachers.count
      @subjects_count = Subject.count
    end
  end

  def pricing
    # Pricing page - no authentication required
  end
end
