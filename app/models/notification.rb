class Notification < ApplicationRecord
  belongs_to :user
  belongs_to :notifiable, polymorphic: true, optional: true

  NOTIFICATION_TYPES = %w[
    welcome
    lesson_shared
    lesson_rated
    collaboration_invite
    subscription_reminder
    system_update
  ].freeze

  validates :title, presence: true
  validates :message, presence: true
  validates :notification_type, presence: true, inclusion: { in: NOTIFICATION_TYPES }

  scope :unread, -> { where(read_at: nil) }
  scope :read, -> { where.not(read_at: nil) }
  scope :recent, -> { order(created_at: :desc) }
  scope :by_type, ->(type) { where(notification_type: type) }

  def read?
    read_at.present?
  end

  def unread?
    read_at.nil?
  end

  def mark_as_read!
    update!(read_at: Time.current)
  end

  def time_ago
    return 'just now' if created_at > 1.minute.ago
    "#{time_ago_in_words(created_at)} ago"
  end

  # Class methods for creating specific notification types
  def self.create_welcome_notification(user)
    create!(
      user: user,
      title: 'Welcome to Lesson Blueprint!',
      message: 'Get started by creating your first AI-powered lesson plan. Click "Create Lesson Plan" to begin.',
      notification_type: 'welcome',
      icon: 'fas fa-star',
      color: 'success'
    )
  end

  def self.create_lesson_shared_notification(recipient, lesson_plan, shared_by)
    create!(
      user: recipient,
      notifiable: lesson_plan,
      title: 'Lesson Plan Shared With You',
      message: "#{shared_by.full_name} shared the lesson plan \"#{lesson_plan.title}\" with you.",
      notification_type: 'lesson_shared',
      icon: 'fas fa-share-alt',
      color: 'info'
    )
  end

  def self.create_lesson_rated_notification(lesson_owner, lesson_plan, rating)
    create!(
      user: lesson_owner,
      notifiable: lesson_plan,
      title: 'Your Lesson Plan Was Rated',
      message: "Someone gave your lesson plan \"#{lesson_plan.title}\" a #{rating.score}-star rating!",
      notification_type: 'lesson_rated',
      icon: 'fas fa-star',
      color: 'warning'
    )
  end

  def self.create_collaboration_invite_notification(recipient, lesson_plan, invited_by)
    create!(
      user: recipient,
      notifiable: lesson_plan,
      title: 'Collaboration Invitation',
      message: "#{invited_by.full_name} invited you to collaborate on \"#{lesson_plan.title}\".",
      notification_type: 'collaboration_invite',
      icon: 'fas fa-users',
      color: 'primary'
    )
  end

  def self.create_subscription_reminder_notification(user)
    create!(
      user: user,
      title: 'Upgrade Your Plan',
      message: "You're approaching your monthly lesson plan limit. Upgrade to Pro for unlimited access!",
      notification_type: 'subscription_reminder',
      icon: 'fas fa-crown',
      color: 'warning'
    )
  end

  def self.mark_all_as_read_for_user(user)
    user.notifications.unread.update_all(read_at: Time.current)
  end

  def self.cleanup_old_notifications
    where('created_at < ?', 3.months.ago).delete_all
  end

  private

  def time_ago_in_words(time)
    # Simple implementation since we can't use Rails helpers in model
    seconds = Time.current - time
    case seconds
    when 0..59
      "#{seconds.to_i} seconds"
    when 60..3599
      "#{(seconds / 60).to_i} minutes"
    when 3600..86399
      "#{(seconds / 3600).to_i} hours"
    else
      "#{(seconds / 86400).to_i} days"
    end
  end
end
