class AddStripeSubscriptionIdToSubscriptions < ActiveRecord::Migration[8.0]
  def change
    add_column :subscriptions, :stripe_subscription_id, :string
  end
end
