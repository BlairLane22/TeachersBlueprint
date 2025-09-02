class CreateRatings < ActiveRecord::Migration[8.0]
  def change
    create_table :ratings do |t|
      t.references :lesson_plan, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :score
      t.text :comment

      t.timestamps
    end

    add_index :ratings, [:user_id, :lesson_plan_id], unique: true
  end
end
