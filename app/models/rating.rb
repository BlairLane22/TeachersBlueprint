class Rating < ApplicationRecord
  belongs_to :lesson_plan
  belongs_to :user

  validates :score, presence: true, inclusion: { in: 1..5 }
  validates :user_id, uniqueness: { scope: :lesson_plan_id, message: "can only rate a lesson plan once" }

  scope :recent, -> { order(created_at: :desc) }
end
