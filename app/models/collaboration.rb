class Collaboration < ApplicationRecord
  belongs_to :lesson_plan
  belongs_to :user
  belongs_to :invited_by, class_name: 'User'
  
  PERMISSIONS = %w[view edit admin].freeze
  STATUSES = %w[pending accepted declined].freeze
  
  validates :permissions, presence: true, inclusion: { in: PERMISSIONS }
  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :user_id, uniqueness: { scope: :lesson_plan_id, message: "is already a collaborator on this lesson plan" }
  
  scope :pending, -> { where(status: 'pending') }
  scope :accepted, -> { where(status: 'accepted') }
  scope :by_permissions, ->(permission) { where(permissions: permission) }
  
  def can_edit?
    permissions.in?(['edit', 'admin'])
  end
  
  def can_admin?
    permissions == 'admin'
  end
  
  def pending?
    status == 'pending'
  end
  
  def accepted?
    status == 'accepted'
  end
end
