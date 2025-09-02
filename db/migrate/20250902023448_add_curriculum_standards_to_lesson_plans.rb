class AddCurriculumStandardsToLessonPlans < ActiveRecord::Migration[8.0]
  def change
    add_column :lesson_plans, :curriculum_standards, :text
  end
end
