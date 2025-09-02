class BillingService
  attr_reader :user

  def initialize(user)
    @user = user
  end

  def available_plans
    {
      'pro' => {
        name: 'Pro',
        price: 19,
        billing_cycle: 'monthly',
        stripe_price_id: 'price_pro_monthly', # TODO: Replace with actual Stripe price ID
        features: [
          'Unlimited lesson plans',
          'AI-powered generation',
          'Advanced templates',
          'PDF, DOCX & Google Docs export',
          'Collaboration tools',
          'Priority support',
          'Curriculum alignment'
        ]
      },
      'team' => {
        name: 'Team',
        price: 99,
        billing_cycle: 'monthly',
        stripe_price_id: 'price_team_monthly', # TODO: Replace with actual Stripe price ID
        features: [
          'Everything in Pro',
          'Team collaboration',
          'Admin dashboard',
          'Bulk lesson management',
          'Advanced analytics',
          'Custom branding',
          'Priority phone support'
        ]
      }
    }
  end

  def current_plan_info
    {
      plan_type: user.subscription_plan,
      subscription: user.active_subscription,
      status: user.active_subscription&.status || 'inactive'
    }
  end

  def usage_statistics
    user.usage_stats
  end

  def billing_history
    # TODO: Replace with actual Stripe billing history
    [
      {
        date: 1.month.ago,
        amount: 19.00,
        status: 'paid',
        plan: 'Pro',
        invoice_url: '#'
      },
      {
        date: 2.months.ago,
        amount: 19.00,
        status: 'paid',
        plan: 'Pro',
        invoice_url: '#'
      }
    ]
  end

  def can_upgrade_to?(plan_type)
    return false unless available_plans.key?(plan_type)
    return false if user.subscription_plan == plan_type
    true
  end

  def requires_payment_method?(plan_type)
    return false if plan_type == 'free'
    !user.has_payment_method?
  end

  def process_upgrade(plan_type)
    unless can_upgrade_to?(plan_type)
      return { success: false, error: "Invalid plan selected or already subscribed to #{plan_type}" }
    end

    if requires_payment_method?(plan_type)
      return { 
        success: false, 
        error: "Please add a payment method before upgrading to #{plan_type.humanize}.",
        requires_payment: true
      }
    end

    begin
      user.activate_pro_subscription!(plan_type)
      { 
        success: true, 
        message: "Payment successful! Welcome to #{plan_type.humanize} plan." 
      }
    rescue => e
      { success: false, error: "Upgrade failed: #{e.message}" }
    end
  end

  def add_payment_method
    begin
      user.add_demo_payment_method!
      { success: true, message: "Payment method added successfully!" }
    rescue => e
      { success: false, error: "Failed to add payment method: #{e.message}" }
    end
  end
end
