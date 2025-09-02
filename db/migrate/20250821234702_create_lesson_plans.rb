class CreateLessonPlans < ActiveRecord::Migration[8.0]
  def change
    create_table :lesson_plans do |t|
      t.string :title
      t.string :topic
      t.integer :duration
      t.text :objectives
      t.text :materials
      t.text :activities
      t.text :assessment
      t.text :differentiation
      t.text :notes
      t.references :user, null: false, foreign_key: true
      t.references :subject, null: false, foreign_key: true
      t.references :grade_level, null: false, foreign_key: true
      t.boolean :public, default: false

      t.timestamps
    end

    add_index :lesson_plans, :public
    add_index :lesson_plans, [:subject_id, :grade_level_id]
    add_index :lesson_plans, :created_at
  end
end
