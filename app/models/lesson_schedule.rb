class LessonSchedule < ApplicationRecord
  belongs_to :user
  belongs_to :lesson_plan
  has_one :lesson_reflection, dependent: :destroy

  validates :scheduled_date, presence: true
  validates :start_time, presence: true
  validates :end_time, presence: true

  validate :end_time_after_start_time
  validate :no_overlapping_schedules

  scope :for_date, ->(date) { where(scheduled_date: date) }
  scope :for_week, ->(start_date, end_date) { where(scheduled_date: start_date..end_date) }
  scope :ordered, -> { order(:scheduled_date, :start_time) }
  scope :taught, -> { joins(:lesson_reflection) }
  scope :with_reflections, -> { includes(:lesson_reflection) }

  def duration_minutes
    return 0 unless start_time && end_time
    
    start_datetime = Time.parse("#{scheduled_date} #{start_time}")
    end_datetime = Time.parse("#{scheduled_date} #{end_time}")
    
    ((end_datetime - start_datetime) / 1.minute).to_i
  end

  def time_range
    "#{start_time.strftime('%H:%M')} - #{end_time.strftime('%H:%M')}"
  end

  def taught?
    lesson_reflection.present?
  end

  def engagement_score
    lesson_reflection&.engagement_score
  end

  def overlaps_with?(other_schedule)
    return false if scheduled_date != other_schedule.scheduled_date
    return false if id == other_schedule.id # Don't compare with self

    start_datetime = Time.parse("#{scheduled_date} #{start_time}")
    end_datetime = Time.parse("#{scheduled_date} #{end_time}")
    other_start = Time.parse("#{other_schedule.scheduled_date} #{other_schedule.start_time}")
    other_end = Time.parse("#{other_schedule.scheduled_date} #{other_schedule.end_time}")

    # Allow lessons that end exactly when another starts (no overlap)
    # Only overlap if there's actual time conflict, not just touching endpoints

    # Check if this lesson starts before the other ends AND this lesson ends after the other starts
    # BUT exclude cases where one ends exactly when the other starts
    overlapping = start_datetime < other_end && end_datetime > other_start

    # Allow adjacent lessons: if one ends exactly when the other starts, it's not an overlap
    adjacent = (end_datetime == other_start) || (start_datetime == other_end)

    overlapping && !adjacent
  end

  private

  def end_time_after_start_time
    return unless start_time && end_time
    
    start_datetime = Time.parse("#{scheduled_date || Date.current} #{start_time}")
    end_datetime = Time.parse("#{scheduled_date || Date.current} #{end_time}")
    
    if end_datetime <= start_datetime
      errors.add(:end_time, 'must be after start time')
    end
  end

  def no_overlapping_schedules
    return unless user && scheduled_date && start_time && end_time
    
    overlapping = user.lesson_schedules
                     .where(scheduled_date: scheduled_date)
                     .where.not(id: id)
    
    overlapping.each do |schedule|
      if overlaps_with?(schedule)
        errors.add(:base, "Schedule overlaps with another lesson: #{schedule.lesson_plan.title}")
        break
      end
    end
  end
end
