class AddFieldsToLessonPlans < ActiveRecord::Migration[8.0]
  def change
    add_column :lesson_plans, :template_type, :string, default: 'standard'
    add_column :lesson_plans, :curriculum_region, :string
    add_column :lesson_plans, :class_size, :integer
    add_column :lesson_plans, :available_resources, :text

    add_index :lesson_plans, :template_type
    add_index :lesson_plans, :curriculum_region
  end
end
