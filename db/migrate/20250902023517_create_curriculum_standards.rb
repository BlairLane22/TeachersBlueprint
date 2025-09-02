class CreateCurriculumStandards < ActiveRecord::Migration[8.0]
  def change
    create_table :curriculum_standards do |t|
      t.string :name
      t.string :code
      t.text :description
      t.references :subject, null: false, foreign_key: true
      t.references :grade_level, null: false, foreign_key: true

      t.timestamps
    end
  end
end
