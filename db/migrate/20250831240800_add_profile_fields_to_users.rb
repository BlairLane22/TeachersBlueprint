class AddProfileFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :bio, :text
    add_column :users, :teaching_subjects, :text
    add_column :users, :years_experience, :integer
    add_column :users, :last_active_at, :datetime
    
    add_index :users, :last_active_at
  end
end
