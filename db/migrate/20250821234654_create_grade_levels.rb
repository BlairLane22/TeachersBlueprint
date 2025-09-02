class CreateGradeLevels < ActiveRecord::Migration[8.0]
  def change
    create_table :grade_levels do |t|
      t.string :name
      t.integer :level
      t.text :description

      t.timestamps
    end
  end
end
