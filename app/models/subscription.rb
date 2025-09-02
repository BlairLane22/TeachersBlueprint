class Subscription < ApplicationRecord
  belongs_to :user

  PLAN_TYPES = %w[free pro team].freeze
  STATUSES = %w[active inactive cancelled].freeze

  validates :plan_type, presence: true, inclusion: { in: PLAN_TYPES }
  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :starts_at, presence: true
  validates :ends_at, presence: true
  validates :user_id, uniqueness: { scope: :status, conditions: -> { where(status: 'active') }, message: "can only have one active subscription" }

  scope :active, -> { where(status: 'active') }
  scope :by_plan_type, ->(plan_type) { where(plan_type: plan_type) }

  def active?
    status == 'active' && starts_at <= Time.current && ends_at > Time.current
  end

  def expired?
    ends_at <= Time.current
  end
end
