class GradeLevel < ApplicationRecord
  has_many :lesson_plans, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :level, presence: true, uniqueness: true, numericality: { greater_than_or_equal_to: 0 }
  validates :description, presence: true

  scope :ordered, -> { order(:level) }
end
