class DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :update_user_activity
  before_action :initialize_dashboard_service

  def index
    dashboard_data = @dashboard_service.dashboard_data

    @stats = dashboard_data[:stats]
    @recent_lessons = dashboard_data[:recent_lessons]
    @recent_activity = dashboard_data[:recent_activity]
    @quick_actions = dashboard_data[:quick_actions]
    @notifications = dashboard_data[:notifications]
    @unread_count = dashboard_data[:unread_count]
    @usage_progress = dashboard_data[:usage_progress]

    # Legacy variables for backward compatibility
    @recent_lesson_plans = @recent_lessons
    @total_lesson_plans = @stats[:total_lessons]
    @public_lesson_plans = current_user.lesson_plans.published.count
    @subscription_plan = current_user.subscription_plan
    @can_create_more = current_user.can_create_lesson_plans?
    @this_month_plans = @stats[:this_month]
    @remaining_free_plans = current_user.remaining_free_lessons
  end

  def profile
    @user = current_user
    @profile_stats = @dashboard_service.profile_data
  end

  def update_profile
    @user = current_user

    if @user.update(user_params)
      redirect_to dashboard_profile_path, notice: 'Profile updated successfully!'
    else
      @profile_stats = @dashboard_service.profile_data
      render :profile, status: :unprocessable_entity
    end
  end

  def mark_notification_read
    notification = current_user.notifications.find(params[:id])
    notification.mark_as_read!

    render json: { status: 'success' }
  rescue ActiveRecord::RecordNotFound
    render json: { status: 'error' }, status: :not_found
  end

  def activity
    @filter = params[:filter]
    @activities = @dashboard_service.build_activity_feed
                    .then { |activities| @dashboard_service.filter_activities(activities, @filter) }
    # Note: Pagination would require kaminari gem
    # .page(params[:page]).per(20)
  end

  private

  def initialize_dashboard_service
    @dashboard_service = DashboardService.new(current_user)
  end

  def verify_pro_access
    unless current_user.has_valid_pro_access?
      flash[:warning] = "Please complete your Pro subscription payment to access premium features."
      redirect_to billing_path
    end
  end

  def update_user_activity
    current_user.update_last_active!
  end

  def user_params
    params.require(:user).permit(
      :first_name, :last_name, :email, :bio, :years_experience,
      teaching_subjects: []
    )
  end
end
