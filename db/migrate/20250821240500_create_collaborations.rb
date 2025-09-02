class CreateCollaborations < ActiveRecord::Migration[8.0]
  def change
    create_table :collaborations do |t|
      t.references :lesson_plan, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :invited_by, null: false, foreign_key: { to_table: :users }
      t.string :permissions, null: false, default: 'view'
      t.string :status, null: false, default: 'pending'

      t.timestamps
    end
    
    add_index :collaborations, [:user_id, :lesson_plan_id], unique: true
    add_index :collaborations, :status
    add_index :collaborations, :permissions
  end
end
