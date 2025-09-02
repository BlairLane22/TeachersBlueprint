module SubscriptionsHelper
  def get_plan_features(plan_type)
    features = {
      'free' => [
        '5 lesson plans per month',
        'Basic templates',
        'PDF & DOCX export',
        'Public library access',
        'Community sharing'
      ],
      'pro' => [
        'Unlimited lesson plans',
        'All lesson templates',
        'Advanced AI features',
        'Curriculum alignment',
        'Personal lesson library',
        'Priority support',
        'Google Classroom integration',
        'Advanced export options'
      ],
      'team' => [
        'Everything in Pro',
        'Up to 50 teacher accounts',
        'Admin dashboard',
        'Shared lesson libraries',
        'Team collaboration tools',
        'Usage analytics',
        'Custom branding',
        'Dedicated support'
      ]
    }
    
    features[plan_type] || features['free']
  end

  def plan_badge_class(plan_type)
    case plan_type
    when 'free' then 'secondary'
    when 'pro' then 'primary'
    when 'team' then 'success'
    else 'secondary'
    end
  end

  def usage_percentage(current, limit)
    return 100 if limit == 0
    [(current.to_f / limit * 100).round, 100].min
  end

  def usage_badge_class(current, limit)
    percentage = usage_percentage(current, limit)
    
    if percentage >= 90
      'danger'
    elsif percentage >= 70
      'warning'
    else
      'success'
    end
  end

  def format_billing_cycle(plan_type)
    case plan_type
    when 'free' then 'Forever Free'
    when 'pro' then '$12/month'
    when 'team' then '$149/month'
    else 'Contact Us'
    end
  end
end
