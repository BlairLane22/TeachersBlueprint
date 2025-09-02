class SubscriptionsController < ApplicationController
  before_action :set_subscription, only: [:show, :update, :cancel]

  def index
    @current_subscription = current_user.active_subscription
    @subscription_history = current_user.subscriptions.order(created_at: :desc)
    @usage_stats = calculate_usage_stats
  end

  def show
  end

  def new
    @plans = subscription_plans
    @current_plan = current_user.subscription_plan
    @usage_stats = calculate_usage_stats
  end

  def create
    plan_type = params[:plan_type]
    
    unless subscription_plans.key?(plan_type)
      redirect_to new_subscription_path, alert: 'Invalid subscription plan selected.'
      return
    end
    
    # Create new subscription
    @subscription = current_user.subscriptions.build(
      plan_type: plan_type,
      status: 'active',
      starts_at: Time.current,
      ends_at: calculate_end_date(plan_type)
    )
    
    # Deactivate current subscription if exists
    current_user.active_subscription&.update(status: 'inactive')
    
    if @subscription.save
      # In a real app, this would integrate with Stripe/PayPal
      # For now, we'll just activate the subscription
      redirect_to subscriptions_path, notice: "Successfully upgraded to #{plan_type.humanize} plan!"
    else
      @plans = subscription_plans
      @current_plan = current_user.subscription_plan
      @usage_stats = calculate_usage_stats
      render :new
    end
  end

  def update
    if @subscription.update(subscription_params)
      redirect_to subscriptions_path, notice: 'Subscription updated successfully.'
    else
      redirect_to subscriptions_path, alert: 'Failed to update subscription.'
    end
  end

  def cancel
    @subscription.update(status: 'cancelled', ends_at: Time.current)
    
    # Create a free subscription
    current_user.subscriptions.create!(
      plan_type: 'free',
      status: 'active',
      starts_at: Time.current,
      ends_at: 1.year.from_now
    )
    
    redirect_to subscriptions_path, notice: 'Subscription cancelled. You now have a free account.'
  end

  def compare_plans
    @plans = subscription_plans
    @current_plan = current_user.subscription_plan
    @usage_stats = calculate_usage_stats
    render layout: false if request.xhr?
  end

  private

  def set_subscription
    @subscription = current_user.subscriptions.find(params[:id])
  end

  def subscription_params
    params.require(:subscription).permit(:plan_type, :status)
  end

  def subscription_plans
    {
      'free' => {
        name: 'Free',
        price: 0,
        billing: 'Forever',
        features: [
          '5 lesson plans per month',
          'Basic templates',
          'PDF & DOCX export',
          'Public library access',
          'Community sharing'
        ],
        limitations: [
          'Limited to 5 plans/month',
          'Basic templates only',
          'No priority support'
        ]
      },
      'pro' => {
        name: 'Pro',
        price: 12,
        billing: 'per month',
        features: [
          'Unlimited lesson plans',
          'All lesson templates',
          'Advanced AI features',
          'Curriculum alignment',
          'Personal lesson library',
          'Priority support',
          'Google Classroom integration',
          'Advanced export options'
        ],
        limitations: []
      },
      'team' => {
        name: 'Team',
        price: 149,
        billing: 'per month',
        features: [
          'Everything in Pro',
          'Up to 50 teacher accounts',
          'Admin dashboard',
          'Shared lesson libraries',
          'Team collaboration tools',
          'Usage analytics',
          'Custom branding',
          'Dedicated support',
          'LMS integrations'
        ],
        limitations: []
      }
    }
  end

  def calculate_end_date(plan_type)
    case plan_type
    when 'free'
      1.year.from_now
    when 'pro'
      1.month.from_now
    when 'team'
      1.month.from_now
    else
      1.month.from_now
    end
  end

  def calculate_usage_stats
    current_month_start = Time.current.beginning_of_month
    
    {
      this_month_plans: current_user.lesson_plans.where('created_at >= ?', current_month_start).count,
      total_plans: current_user.lesson_plans.count,
      public_plans: current_user.lesson_plans.published.count,
      total_ratings_received: current_user.lesson_plans.joins(:ratings).count,
      average_rating: current_user.lesson_plans.joins(:ratings).average('ratings.score')&.round(1) || 0,
      plans_this_week: current_user.lesson_plans.where('created_at >= ?', 1.week.ago).count,
      most_popular_subject: current_user.lesson_plans.joins(:subject)
                                        .group('subjects.name')
                                        .order(Arel.sql('COUNT(*) DESC'))
                                        .limit(1)
                                        .pluck('subjects.name')
                                        .first
    }
  end
end
