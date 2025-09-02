class CreateLessonSchedules < ActiveRecord::Migration[8.0]
  def change
    create_table :lesson_schedules do |t|
      t.references :user, null: false, foreign_key: true
      t.references :lesson_plan, null: false, foreign_key: true
      t.date :scheduled_date
      t.time :start_time
      t.time :end_time

      t.timestamps
    end
  end
end
