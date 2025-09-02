class LessonStandard < ApplicationRecord
  belongs_to :lesson_plan
  belongs_to :curriculum_standard

  validates :lesson_plan_id, uniqueness: { scope: :curriculum_standard_id }
end
