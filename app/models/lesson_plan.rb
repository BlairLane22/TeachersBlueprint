class LessonPlan < ApplicationRecord
  belongs_to :user
  belongs_to :subject
  belongs_to :grade_level
  has_many :ratings, dependent: :destroy
  has_many :collaborations, dependent: :destroy
  has_many :collaborators, through: :collaborations, source: :user
  has_many :lesson_schedules, dependent: :destroy
  has_many :lesson_standards, dependent: :destroy
  has_many :curriculum_standards, through: :lesson_standards

  validates :title, presence: true
  validates :topic, presence: true
  validates :duration, presence: true, numericality: { greater_than: 0 }
  validates :objectives, presence: true
  validates :activities, presence: true
  validates :template_type, inclusion: { in: LessonTemplateService.available_templates.keys }
  validates :class_size, numericality: { greater_than: 0 }, allow_blank: true

  scope :published, -> { where(public: true) }
  scope :private_plans, -> { where(public: false) }
  scope :recent, -> { order(created_at: :desc) }
  scope :by_subject, ->(subject) { where(subject: subject) }
  scope :by_grade_level, ->(grade_level) { where(grade_level: grade_level) }

  # Update scheduled lesson durations when lesson plan duration changes
  after_update :update_scheduled_lesson_durations, if: :saved_change_to_duration?

  def average_rating
    return 0 if ratings.empty?
    ratings.average(:score).round(1)
  end

  def rating_count
    ratings.count
  end

  def template_name
    LessonTemplateService.available_templates[template_type] || 'Standard Lesson'
  end

  def curriculum_region_name
    region_mapping = CurriculumStandardsService.available_regions.to_h.invert
    region_mapping[curriculum_region] || curriculum_region&.humanize
  end

  def estimated_prep_time
    case template_type
    when 'quick' then '15-20 minutes'
    when 'standard' then '30-45 minutes'
    when 'extended' then '60-90 minutes'
    when 'project_based' then '2-3 hours'
    else '30-45 minutes'
    end
  end

  def difficulty_level
    grade_level.level <= 2 ? 'Beginner' :
    grade_level.level <= 5 ? 'Elementary' :
    grade_level.level <= 8 ? 'Intermediate' : 'Advanced'
  end

  def self.by_template_type(template_type)
    where(template_type: template_type)
  end

  def self.by_curriculum_region(region)
    where(curriculum_region: region)
  end

  def can_be_edited_by?(user)
    return true if self.user == user
    collaborations.accepted.where(user: user, permissions: ['edit', 'admin']).exists?
  end

  def can_be_viewed_by?(user)
    return true if public?
    return true if self.user == user
    collaborations.accepted.where(user: user).exists?
  end

  def collaboration_for_user(user)
    collaborations.find_by(user: user)
  end

  def has_collaborator?(user)
    collaborations.accepted.where(user: user).exists?
  end

  private

  def update_scheduled_lesson_durations
    # Update all scheduled lessons for this lesson plan with the new duration
    lesson_schedules.find_each do |schedule|
      new_end_time = calculate_end_time(schedule.start_time.strftime('%H:%M'), duration)
      schedule.update_column(:end_time, new_end_time)
    end
  end

  def calculate_end_time(start_time, duration_minutes)
    start = Time.parse(start_time)
    (start + duration_minutes.minutes).strftime('%H:%M')
  end
end
