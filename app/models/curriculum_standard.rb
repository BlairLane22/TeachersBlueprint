class CurriculumStandard < ApplicationRecord
  belongs_to :subject
  belongs_to :grade_level
  has_many :lesson_standards, dependent: :destroy
  has_many :lesson_plans, through: :lesson_standards

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { scope: [:subject_id, :grade_level_id] }
  validates :description, presence: true

  scope :for_subject, ->(subject) { where(subject: subject) }
  scope :for_grade, ->(grade_level) { where(grade_level: grade_level) }
  scope :covered_by_user, ->(user) do
    joins(lesson_plans: :lesson_schedules)
      .where(lesson_schedules: { user: user })
      .distinct
  end

  def coverage_percentage_for_user(user)
    total_lessons = lesson_plans.joins(:lesson_schedules)
                               .where(lesson_schedules: { user: user })
                               .count

    return 0 if total_lessons == 0

    taught_lessons = lesson_plans.joins(lesson_schedules: :lesson_reflection)
                                .where(lesson_schedules: { user: user })
                                .count

    (taught_lessons.to_f / total_lessons * 100).round(1)
  end

  def is_covered_by_user?(user)
    lesson_plans.joins(lesson_schedules: :lesson_reflection)
               .where(lesson_schedules: { user: user })
               .exists?
  end
end
