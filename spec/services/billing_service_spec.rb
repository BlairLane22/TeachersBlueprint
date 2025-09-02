require 'rails_helper'

RSpec.describe BillingService, type: :service do
  let(:user) { create(:user) }
  let(:pro_user) { create(:user, :with_pro_subscription) }
  let(:service) { described_class.new(user) }

  describe '#initialize' do
    it 'sets the user' do
      expect(service.user).to eq(user)
    end
  end

  describe '#available_plans' do
    it 'returns hash of available subscription plans' do
      plans = service.available_plans
      
      expect(plans).to be_a(Hash)
      expect(plans).to have_key('pro')
      expect(plans).to have_key('team')
      
      expect(plans['pro']).to include(:name, :price, :billing_cycle, :features)
      expect(plans['pro'][:name]).to eq('Pro')
      expect(plans['pro'][:price]).to eq(19)
    end
  end

  describe '#current_plan_info' do
    it 'returns current plan information' do
      info = service.current_plan_info
      
      expect(info).to include(:plan_type, :subscription, :status)
      expect(info[:plan_type]).to eq('free')
    end

    it 'returns pro plan info for pro users' do
      pro_service = described_class.new(pro_user)
      info = pro_service.current_plan_info
      
      expect(info[:plan_type]).to eq('pro')
      expect(info[:subscription]).to be_present
    end
  end

  describe '#usage_statistics' do
    before do
      create_list(:lesson_plan, 3, user: user, created_at: 2.weeks.ago)
      create_list(:lesson_plan, 2, user: user, created_at: 1.week.ago, public: true)
    end

    it 'returns usage statistics' do
      stats = service.usage_statistics
      
      expect(stats).to include(
        :lessons_created_this_month,
        :total_lessons,
        :lessons_used_of_free,
        :lessons_shared,
        :average_rating
      )
      
      expect(stats[:total_lessons]).to eq(5)
      expect(stats[:lessons_shared]).to eq(2)
    end
  end

  describe '#billing_history' do
    it 'returns mock billing history for demo' do
      history = service.billing_history
      
      expect(history).to be_an(Array)
      expect(history.first).to include(:date, :amount, :status, :plan, :invoice_url)
    end
  end

  describe '#can_upgrade_to?' do
    it 'returns true for valid plan types' do
      expect(service.can_upgrade_to?('pro')).to be true
      expect(service.can_upgrade_to?('team')).to be true
    end

    it 'returns false for invalid plan types' do
      expect(service.can_upgrade_to?('invalid')).to be false
      expect(service.can_upgrade_to?('')).to be false
    end

    it 'returns false if user already has the plan' do
      pro_service = described_class.new(pro_user)
      expect(pro_service.can_upgrade_to?('pro')).to be false
    end
  end

  describe '#requires_payment_method?' do
    it 'returns true when user has no payment method' do
      expect(service.requires_payment_method?('pro')).to be true
    end

    it 'returns false when user has payment method' do
      user.update!(has_payment_method: true, stripe_customer_id: 'cus_123')
      expect(service.requires_payment_method?('pro')).to be false
    end

    it 'returns false for free plan' do
      expect(service.requires_payment_method?('free')).to be false
    end
  end

  describe '#process_upgrade' do
    context 'when user has payment method' do
      before do
        user.update!(has_payment_method: true, stripe_customer_id: 'cus_123')
      end

      it 'successfully upgrades user to pro' do
        result = service.process_upgrade('pro')

        expect(result[:success]).to be true
        expect(result[:message]).to include('successful')

        user.reload
        expect(user.subscription_plan).to eq('pro')
      end
    end

    context 'when user has no payment method' do
      it 'returns error requiring payment method' do
        result = service.process_upgrade('pro')
        
        expect(result[:success]).to be false
        expect(result[:error]).to include('payment method')
      end
    end

    context 'with invalid plan' do
      it 'returns error for invalid plan' do
        result = service.process_upgrade('invalid')
        
        expect(result[:success]).to be false
        expect(result[:error]).to include('Invalid plan')
      end
    end
  end

  describe '#add_payment_method' do
    it 'adds demo payment method to user' do
      result = service.add_payment_method
      
      expect(result[:success]).to be true
      
      user.reload
      expect(user.has_payment_method?).to be true
      expect(user.last_four).to eq('4242')
      expect(user.card_brand).to eq('visa')
    end
  end
end
