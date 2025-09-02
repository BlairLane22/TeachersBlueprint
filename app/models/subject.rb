class Subject < ApplicationRecord
  has_many :lesson_plans, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :description, presence: true

  scope :ordered, -> { order(:name) }
end
