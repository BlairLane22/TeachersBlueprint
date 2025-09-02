require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'basic functionality' do
    it 'can be created with valid attributes' do
      user = User.new(
        first_name: "John",
        last_name: "Doe",
        email: "john@example.com",
        password: "password123",
        password_confirmation: "password123",
        role: "teacher",
        school: "Test School",
        region: "common_core"
      )
      
      expect(user).to be_valid
      expect(user.save).to be true
    end
    
    it 'requires essential fields' do
      user = User.new
      expect(user).not_to be_valid
      expect(user.errors[:email]).to be_present
      expect(user.errors[:password]).to be_present
    end
    
    it 'has a full_name method' do
      user = build(:user, first_name: "John", last_name: "Doe")
      expect(user.full_name).to eq("John Doe")
    end
    
    it 'has default subscription plan' do
      user = create(:user)
      expect(user.subscription_plan).to eq('free')
    end
    
    it 'can create lesson plans' do
      user = create(:user)
      expect(user).to respond_to(:lesson_plans)
    end
  end

  describe 'profile enhancements' do
    let(:user) { create(:user) }

    it 'has avatar_url method' do
      expect(user).to respond_to(:avatar_url)
    end

    it 'returns gravatar URL for avatar' do
      user.email = 'test@example.com'
      expect(user.avatar_url).to include('gravatar.com')
      expect(user.avatar_url).to include('d=mp') # mystery person default
    end

    it 'has display_name method' do
      expect(user.display_name).to eq(user.full_name)
    end

    it 'has bio field' do
      user.bio = 'Experienced teacher'
      expect(user.bio).to eq('Experienced teacher')
    end

    it 'has teaching_subjects array' do
      user.teaching_subjects = ['Mathematics', 'Science']
      expect(user.teaching_subjects).to include('Mathematics')
      expect(user.teaching_subjects).to include('Science')
    end

    it 'has years_experience field' do
      user.years_experience = 5
      expect(user.years_experience).to eq(5)
    end
  end

  describe 'dashboard statistics' do
    let(:user) { create(:user) }
    let(:subject_math) { create(:subject, name: 'Mathematics') }
    let(:grade_level) { create(:grade_level) }

    before do
      create(:lesson_plan, user: user, subject: subject_math, grade_level: grade_level, created_at: 1.day.ago)
      create(:lesson_plan, user: user, subject: subject_math, grade_level: grade_level, created_at: 5.days.ago)
    end

    it 'calculates total lesson plans' do
      expect(user.total_lesson_plans).to eq(2)
    end

    it 'calculates lesson plans this month' do
      expect(user.lesson_plans_this_month).to eq(2)
    end

    it 'calculates lesson plans this week' do
      expect(user.lesson_plans_this_week).to eq(2)
    end

    it 'finds favorite subject' do
      expect(user.favorite_subject).to eq('Mathematics')
    end

    it 'calculates average lesson rating' do
      lesson = user.lesson_plans.first
      create(:rating, lesson_plan: lesson, score: 4)
      create(:rating, lesson_plan: lesson, score: 5)

      expect(user.average_lesson_rating).to eq(4.5)
    end
  end

  describe 'activity tracking' do
    let(:user) { create(:user) }

    it 'updates last_active_at when user is active' do
      expect(user.last_active_at).to be_nil
      user.update_last_active!
      expect(user.last_active_at).to be_present
    end

    it 'checks if user was recently active' do
      user.update(last_active_at: 1.hour.ago)
      expect(user.recently_active?).to be true

      user.update(last_active_at: 1.week.ago)
      expect(user.recently_active?).to be false
    end
  end

  describe 'subscription management' do
    let(:user) { create(:user) }
    let(:pro_user) { create(:user, :with_pro_subscription) }
    let(:free_user) { create(:user, :with_free_subscription) }

    describe '#can_create_lesson_plans?' do
      context 'with pro subscription' do
        it 'returns true' do
          expect(pro_user.can_create_lesson_plans?).to be true
        end
      end

      context 'with free subscription' do
        it 'returns true when under limit' do
          create_list(:lesson_plan, 3, user: free_user)
          expect(free_user.can_create_lesson_plans?).to be true
        end

        it 'returns false when at limit' do
          create_list(:lesson_plan, 5, user: free_user)
          expect(free_user.can_create_lesson_plans?).to be false
        end
      end
    end

    describe '#can_create_private_lessons?' do
      it 'returns true for pro users' do
        expect(pro_user.can_create_private_lessons?).to be true
      end

      it 'returns false for free users' do
        expect(free_user.can_create_private_lessons?).to be false
      end
    end

    describe '#has_valid_pro_access?' do
      context 'with free subscription' do
        it 'returns false' do
          expect(free_user.has_valid_pro_access?).to be false
        end
      end

      context 'with pro subscription' do
        it 'returns true for established subscription' do
          pro_user.active_subscription.update!(created_at: 1.hour.ago)
          expect(pro_user.has_valid_pro_access?).to be true
        end

        it 'returns false for newly created subscription' do
          pro_user.active_subscription.update!(created_at: 1.minute.ago)
          expect(pro_user.has_valid_pro_access?).to be false
        end
      end
    end

    describe '#remaining_free_lessons' do
      context 'with free subscription' do
        it 'returns remaining lessons count' do
          create_list(:lesson_plan, 3, user: free_user)
          expect(free_user.remaining_free_lessons).to eq(2)
        end

        it 'returns 0 when at limit' do
          create_list(:lesson_plan, 5, user: free_user)
          expect(free_user.remaining_free_lessons).to eq(0)
        end
      end

      context 'with pro subscription' do
        it 'returns nil' do
          expect(pro_user.remaining_free_lessons).to be_nil
        end
      end
    end

    describe '#activate_pro_subscription!' do
      it 'deactivates current subscription and creates new pro subscription' do
        old_subscription_id = free_user.active_subscription.id

        free_user.activate_pro_subscription!('pro')

        free_user.reload
        expect(free_user.subscription_plan).to eq('pro')
        expect(free_user.active_subscription.id).not_to eq(old_subscription_id)
      end

      it 'sets correct subscription attributes' do
        free_user.activate_pro_subscription!('pro')
        subscription = free_user.active_subscription

        expect(subscription.plan_type).to eq('pro')
        expect(subscription.status).to eq('active')
        expect(subscription.starts_at).to be_within(1.second).of(Time.current)
        expect(subscription.ends_at).to be_within(1.second).of(1.month.from_now)
      end
    end
  end

  describe 'payment methods' do
    let(:user) { create(:user) }

    describe '#has_payment_method?' do
      it 'returns true when user has payment method' do
        user.update!(has_payment_method: true, stripe_customer_id: 'cus_123')
        expect(user.has_payment_method?).to be true
      end

      it 'returns false when user has no payment method' do
        expect(user.has_payment_method?).to be false
      end

      it 'returns false when stripe_customer_id is missing' do
        user.update!(has_payment_method: true)
        expect(user.has_payment_method?).to be false
      end
    end

    describe '#payment_method_display' do
      it 'returns masked card info when payment method exists' do
        user.update!(
          has_payment_method: true,
          stripe_customer_id: 'cus_123',
          last_four: '4242',
          card_brand: 'visa'
        )
        expect(user.payment_method_display).to eq('•••• •••• •••• 4242 (Visa)')
      end

      it 'returns no payment method message when none exists' do
        expect(user.payment_method_display).to eq('No payment method')
      end
    end

    describe '#add_demo_payment_method!' do
      it 'adds demo payment method details' do
        user.add_demo_payment_method!

        expect(user.has_payment_method).to be true
        expect(user.stripe_customer_id).to start_with('cus_')
        expect(user.last_four).to eq('4242')
        expect(user.card_brand).to eq('visa')
      end
    end
  end

  describe 'statistics and analytics' do
    let(:user) { create(:user) }

    before do
      create_list(:lesson_plan, 3, user: user, created_at: 2.weeks.ago)
      create_list(:lesson_plan, 2, user: user, created_at: 3.days.ago, public: true)
    end

    describe '#usage_stats' do
      it 'returns correct usage statistics' do
        stats = user.usage_stats

        expect(stats[:lessons_created_this_month]).to eq(5)
        expect(stats[:total_lessons]).to eq(5)
        expect(stats[:lessons_used_of_free]).to eq(5)
        expect(stats[:lessons_shared]).to eq(2)
      end
    end

    describe '#dashboard_stats' do
      it 'returns correct dashboard statistics' do
        stats = user.dashboard_stats

        expect(stats[:total_lessons]).to eq(5)
        expect(stats[:this_month]).to eq(5)
        expect(stats[:this_week]).to eq(2)
      end
    end

    describe '#profile_stats' do
      it 'returns profile statistics' do
        stats = user.profile_stats

        expect(stats).to include(:total_lessons, :total_ratings, :average_rating, :member_since, :last_active)
        expect(stats[:member_since]).to eq(user.created_at)
      end
    end
  end
end
