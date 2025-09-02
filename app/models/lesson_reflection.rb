class LessonReflection < ApplicationRecord
  belongs_to :lesson_schedule

  validates :engagement_score, presence: true, inclusion: { in: 1..5 }
  validates :participation_level, presence: true, inclusion: { in: %w[low medium high] }

  scope :high_engagement, -> { where(engagement_score: 4..5) }
  scope :low_engagement, -> { where(engagement_score: 1..2) }
  scope :by_participation, ->(level) { where(participation_level: level) }

  def engagement_level
    case engagement_score
    when 1..2 then 'low'
    when 3 then 'medium'
    when 4..5 then 'high'
    end
  end

  def self.average_engagement_for_user(user)
    joins(lesson_schedule: :user)
      .where(users: { id: user.id })
      .average(:engagement_score)
      .to_f
      .round(1)
  end

  def self.engagement_trends_for_user(user, weeks: 4)
    joins(lesson_schedule: :user)
      .where(users: { id: user.id })
      .where('lesson_schedules.scheduled_date >= ?', weeks.weeks.ago)
      .joins(:lesson_schedule)
      .group("DATE_TRUNC('week', lesson_schedules.scheduled_date)")
      .average(:engagement_score)
  end
end
