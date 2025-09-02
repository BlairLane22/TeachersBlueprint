class CreateLessonReflections < ActiveRecord::Migration[8.0]
  def change
    create_table :lesson_reflections do |t|
      t.references :lesson_schedule, null: false, foreign_key: true
      t.integer :engagement_score
      t.string :participation_level
      t.text :notes

      t.timestamps
    end
  end
end
