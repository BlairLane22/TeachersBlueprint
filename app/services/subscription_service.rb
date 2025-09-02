class SubscriptionService
  attr_reader :user

  def initialize(user)
    @user = user
  end

  def create_subscription(plan_type)
    # Ensure plan_type is valid
    plan_type = 'free' unless %w[free pro team].include?(plan_type)
    
    # Create subscription
    subscription = user.subscriptions.build(
      plan_type: plan_type,
      status: 'active',
      starts_at: Time.current,
      ends_at: calculate_end_date(plan_type)
    )
    
    subscription.save!
    subscription
  end

  def activate_pro_subscription!(plan_type)
    user.activate_pro_subscription!(plan_type)
  end

  def handle_intended_plan(plan_type, session)
    # Only create free subscriptions automatically
    # Pro/Team subscriptions require payment verification
    if plan_type == 'pro' || plan_type == 'team'
      # Store the intended plan for later activation after payment
      session[:intended_plan] = plan_type
      actual_plan = 'free' # Start with free until payment is confirmed
    else
      actual_plan = plan_type
    end

    {
      intended_plan: session[:intended_plan],
      actual_plan: actual_plan
    }
  end

  def subscription_redirect_path(intended_plan)
    if intended_plan == 'pro' || intended_plan == 'team'
      {
        path: :billing_path,
        message: "Welcome to Lesson Blueprint! Please complete your #{intended_plan.humanize} subscription to access premium features."
      }
    else
      {
        path: :dashboard_path,
        message: "Welcome to Lesson Blueprint! You're on the Free plan."
      }
    end
  end

  private

  def calculate_end_date(plan_type)
    case plan_type
    when 'free'
      100.years.from_now # Free plan never expires
    when 'pro'
      1.month.from_now # Pro trial for 1 month
    when 'team'
      1.month.from_now # Team trial for 1 month
    else
      100.years.from_now
    end
  end
end
