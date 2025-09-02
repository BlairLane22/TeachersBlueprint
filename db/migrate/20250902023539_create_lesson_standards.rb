class CreateLessonStandards < ActiveRecord::Migration[8.0]
  def change
    create_table :lesson_standards do |t|
      t.references :lesson_plan, null: false, foreign_key: true
      t.references :curriculum_standard, null: false, foreign_key: true

      t.timestamps
    end
  end
end
