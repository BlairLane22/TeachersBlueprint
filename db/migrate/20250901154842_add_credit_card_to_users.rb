class AddCreditCardToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :stripe_customer_id, :string
    add_column :users, :has_payment_method, :boolean
    add_column :users, :last_four, :string
    add_column :users, :card_brand, :string
  end
end
