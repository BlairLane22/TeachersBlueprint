require 'rails_helper'

RSpec.describe SubscriptionService, type: :service do
  include ActiveSupport::Testing::TimeHelpers
  let(:user) { create(:user) }
  let(:service) { described_class.new(user) }

  describe '#initialize' do
    it 'sets the user' do
      expect(service.user).to eq(user)
    end
  end

  describe '#create_subscription' do
    it 'creates free subscription by default' do
      subscription = service.create_subscription('free')
      
      expect(subscription).to be_persisted
      expect(subscription.plan_type).to eq('free')
      expect(subscription.status).to eq('active')
      expect(subscription.starts_at).to be_within(1.second).of(Time.current)
    end

    it 'creates pro subscription with correct end date' do
      subscription = service.create_subscription('pro')
      
      expect(subscription.plan_type).to eq('pro')
      expect(subscription.ends_at).to be_within(1.second).of(1.month.from_now)
    end

    it 'creates team subscription with correct end date' do
      subscription = service.create_subscription('team')
      
      expect(subscription.plan_type).to eq('team')
      expect(subscription.ends_at).to be_within(1.second).of(1.month.from_now)
    end

    it 'defaults to free plan for invalid plan types' do
      subscription = service.create_subscription('invalid')
      
      expect(subscription.plan_type).to eq('free')
    end
  end

  describe '#activate_pro_subscription!' do
    let(:free_user) { create(:user, :with_free_subscription) }
    let(:free_service) { described_class.new(free_user) }

    it 'deactivates current subscription' do
      old_subscription = free_user.active_subscription
      
      free_service.activate_pro_subscription!('pro')
      
      old_subscription.reload
      expect(old_subscription.status).to eq('cancelled')
    end

    it 'creates new pro subscription' do
      free_service.activate_pro_subscription!('pro')
      
      free_user.reload
      new_subscription = free_user.active_subscription
      
      expect(new_subscription.plan_type).to eq('pro')
      expect(new_subscription.status).to eq('active')
      expect(new_subscription.stripe_subscription_id).to start_with('sim_')
    end

    it 'sets correct dates for pro subscription' do
      travel_to Time.current do
        free_service.activate_pro_subscription!('pro')

        subscription = free_user.active_subscription
        expect(subscription.starts_at).to be_within(1.second).of(Time.current)
        expect(subscription.ends_at).to be_within(1.second).of(1.month.from_now)
      end
    end
  end

  describe '#calculate_end_date' do
    it 'returns far future for free plan' do
      end_date = service.send(:calculate_end_date, 'free')
      expect(end_date).to be > 50.years.from_now
    end

    it 'returns 1 month from now for pro plan' do
      end_date = service.send(:calculate_end_date, 'pro')
      expect(end_date).to be_within(1.second).of(1.month.from_now)
    end

    it 'returns 1 month from now for team plan' do
      end_date = service.send(:calculate_end_date, 'team')
      expect(end_date).to be_within(1.second).of(1.month.from_now)
    end

    it 'defaults to far future for unknown plans' do
      end_date = service.send(:calculate_end_date, 'unknown')
      expect(end_date).to be > 50.years.from_now
    end
  end

  describe '#handle_intended_plan' do
    it 'stores intended plan in session for pro plans' do
      session = {}
      result = service.handle_intended_plan('pro', session)
      
      expect(result[:actual_plan]).to eq('free')
      expect(session[:intended_plan]).to eq('pro')
    end

    it 'stores intended plan in session for team plans' do
      session = {}
      result = service.handle_intended_plan('team', session)
      
      expect(result[:actual_plan]).to eq('free')
      expect(session[:intended_plan]).to eq('team')
    end

    it 'does not modify session for free plans' do
      session = {}
      result = service.handle_intended_plan('free', session)
      
      expect(result[:actual_plan]).to eq('free')
      expect(session[:intended_plan]).to be_nil
    end
  end

  describe '#subscription_redirect_path' do
    it 'returns billing path for pro intended plan' do
      path = service.subscription_redirect_path('pro')
      expect(path[:path]).to eq(:billing_path)
      expect(path[:message]).to include('Pro subscription')
    end

    it 'returns dashboard path for free plan' do
      path = service.subscription_redirect_path('free')
      expect(path[:path]).to eq(:dashboard_path)
      expect(path[:message]).to include('Free plan')
    end
  end
end
