class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :lesson_plans, dependent: :destroy
  has_many :lesson_schedules, dependent: :destroy
  has_many :ratings, dependent: :destroy
  has_many :subscriptions, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_one :active_subscription, -> { where(status: 'active') }, class_name: 'Subscription'

  ROLES = %w[teacher admin].freeze

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :role, presence: true, inclusion: { in: ROLES }

  scope :teachers, -> { where(role: 'teacher') }
  scope :admins, -> { where(role: 'admin') }

  def full_name
    "#{first_name} #{last_name}"
  end

  def teacher?
    role == 'teacher'
  end

  def admin?
    role == 'admin'
  end

  def subscription_plan
    active_subscription&.plan_type || 'free'
  end

  def can_create_lesson_plans?
    return true if subscription_plan == 'pro' || subscription_plan == 'team'
    lesson_plans.count < 5
  end

  def can_create_private_lessons?
    subscription_plan != 'free'
  end

  def can_access_analytics?
    subscription_plan == 'pro' || subscription_plan == 'team'
  end

  def has_valid_pro_access?
    # Check if user has a valid Pro subscription with payment verification
    return false unless subscription_plan == 'pro' || subscription_plan == 'team'

    # In a real app, this would check Stripe subscription status
    # For now, we'll check if they have an active subscription that wasn't just created
    active_sub = active_subscription
    return false unless active_sub

    # If subscription was created in the last 5 minutes and is Pro, require payment verification
    if (active_sub.created_at > 5.minutes.ago) && (active_sub.plan_type == 'pro' || active_sub.plan_type == 'team')
      # This would be replaced with actual Stripe payment verification
      return false
    end

    true
  end

  def has_payment_method?
    has_payment_method == true && stripe_customer_id.present?
  end

  def payment_method_display
    return "No payment method" unless has_payment_method?
    "•••• •••• •••• #{last_four} (#{card_brand&.capitalize})"
  end

  # Profile enhancements
  def avatar_url(size = 80)
    require 'digest/md5'
    hash = Digest::MD5.hexdigest(email.downcase)
    "https://www.gravatar.com/avatar/#{hash}?s=#{size}&d=mp"
  end

  def display_name
    full_name
  end

  def teaching_subjects_array
    return [] if teaching_subjects.blank?
    teaching_subjects.split(',').map(&:strip)
  end

  def teaching_subjects_array=(subjects)
    self.teaching_subjects = subjects.join(', ') if subjects.is_a?(Array)
  end

  # Dashboard statistics
  def total_lesson_plans
    lesson_plans.count
  end

  def lesson_plans_this_month
    lesson_plans.where('created_at >= ?', 1.month.ago).count
  end

  def lesson_plans_this_week
    lesson_plans.where('created_at >= ?', 1.week.ago).count
  end

  def favorite_subject
    lesson_plans.joins(:subject)
                .group('subjects.name')
                .count
                .max_by { |_, count| count }
                &.first
  end

  def average_lesson_rating
    ratings_for_lessons = Rating.joins(:lesson_plan)
                                .where(lesson_plans: { user_id: id })
    return 0 if ratings_for_lessons.empty?
    ratings_for_lessons.average(:score).round(1)
  end

  # Activity tracking
  def update_last_active!
    update_column(:last_active_at, Time.current)
  end

  def recently_active?(threshold = 24.hours)
    last_active_at && last_active_at > threshold.ago
  end

  # Statistics and Analytics Methods
  def usage_stats
    {
      lessons_created_this_month: lesson_plans.where('created_at >= ?', 1.month.ago).count,
      total_lessons: lesson_plans.count,
      lessons_used_of_free: lesson_plans.count,
      lessons_shared: lesson_plans.where(public: true).count,
      average_rating: average_lesson_rating
    }
  end

  def dashboard_stats
    {
      total_lessons: total_lesson_plans,
      this_month: lesson_plans_this_month,
      this_week: lesson_plans_this_week,
      average_rating: average_lesson_rating,
      favorite_subject: favorite_subject
    }
  end

  def profile_stats
    {
      total_lessons: total_lesson_plans,
      total_ratings: Rating.joins(:lesson_plan).where(lesson_plans: { user_id: id }).count,
      average_rating: average_lesson_rating,
      member_since: created_at,
      last_active: last_active_at
    }
  end

  # Subscription Management Methods
  def remaining_free_lessons
    return nil unless subscription_plan == 'free'
    [0, 5 - lesson_plans.count].max
  end

  def activate_pro_subscription!(plan_type)
    transaction do
      # Deactivate current subscription
      subscriptions.active.update_all(status: 'cancelled')

      # Create new Pro subscription
      subscriptions.create!(
        plan_type: plan_type,
        status: 'active',
        starts_at: Time.current,
        ends_at: 1.month.from_now,
        stripe_subscription_id: "sim_#{SecureRandom.hex(8)}"
      )
    end
  end

  def add_demo_payment_method!
    update!(
      stripe_customer_id: "cus_#{SecureRandom.hex(8)}",
      has_payment_method: true,
      last_four: "4242",
      card_brand: "visa"
    )
  end
end
