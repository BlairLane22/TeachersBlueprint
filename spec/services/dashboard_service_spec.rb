require 'rails_helper'

RSpec.describe DashboardService, type: :service do
  let(:user) { create(:user) }
  let(:service) { described_class.new(user) }

  describe '#initialize' do
    it 'sets the user' do
      expect(service.user).to eq(user)
    end
  end

  describe '#dashboard_data' do
    before do
      create_list(:lesson_plan, 3, user: user, created_at: 1.week.ago)
      create_list(:lesson_plan, 2, user: user, created_at: 2.days.ago)
    end

    it 'returns complete dashboard data' do
      data = service.dashboard_data
      
      expect(data).to include(
        :stats, :recent_lessons, :recent_activity, :quick_actions,
        :notifications, :unread_count, :usage_progress
      )
    end

    it 'includes correct statistics' do
      data = service.dashboard_data
      stats = data[:stats]
      
      expect(stats[:total_lessons]).to eq(5)
      expect(stats[:this_month]).to eq(5)
      expect(stats[:this_week]).to eq(2)
    end

    it 'includes recent lessons' do
      data = service.dashboard_data
      
      expect(data[:recent_lessons].count).to eq(5)
      expect(data[:recent_lessons].first).to be_a(LessonPlan)
    end
  end

  describe '#build_recent_activity' do
    before do
      create_list(:lesson_plan, 2, user: user, created_at: 1.day.ago)
    end

    it 'returns array of activity items' do
      activities = service.build_recent_activity
      
      expect(activities).to be_an(Array)
      expect(activities.size).to be <= 5
    end

    it 'includes lesson creation activities' do
      activities = service.build_recent_activity
      lesson_activities = activities.select { |a| a[:type] == 'lesson_created' }
      
      expect(lesson_activities.size).to eq(2)
      expect(lesson_activities.first).to include(:title, :time, :icon, :color)
    end

    it 'sorts activities by time descending' do
      activities = service.build_recent_activity
      times = activities.map { |a| a[:time] }
      
      expect(times).to eq(times.sort.reverse)
    end
  end

  describe '#build_quick_actions' do
    it 'returns array of quick action items' do
      actions = service.build_quick_actions
      
      expect(actions).to be_an(Array)
      expect(actions.size).to be > 0
    end

    it 'includes create lesson plan action' do
      actions = service.build_quick_actions
      create_action = actions.find { |a| a[:title] == 'Create Lesson Plan' }
      
      expect(create_action).to be_present
      expect(create_action).to include(:description, :url, :icon, :color)
    end

    it 'includes my lesson plans action' do
      actions = service.build_quick_actions
      plans_action = actions.find { |a| a[:title] == 'My Lesson Plans' }
      
      expect(plans_action).to be_present
    end
  end

  describe '#calculate_usage_progress' do
    context 'for free users' do
      let(:free_user) { create(:user, :with_free_subscription) }
      let(:free_service) { described_class.new(free_user) }

      it 'returns usage progress data' do
        create_list(:lesson_plan, 3, user: free_user)
        progress = free_service.calculate_usage_progress
        
        expect(progress).to include(:current, :limit, :percentage)
        expect(progress[:current]).to eq(3)
        expect(progress[:limit]).to eq(5)
        expect(progress[:percentage]).to eq(60)
      end

      it 'handles zero lessons' do
        progress = free_service.calculate_usage_progress
        
        expect(progress[:current]).to eq(0)
        expect(progress[:percentage]).to eq(0)
      end
    end

    context 'for pro users' do
      let(:pro_user) { create(:user, :with_pro_subscription) }
      let(:pro_service) { described_class.new(pro_user) }

      it 'returns nil for pro users' do
        progress = pro_service.calculate_usage_progress
        expect(progress).to be_nil
      end
    end
  end

  describe '#profile_data' do
    it 'returns profile statistics' do
      data = service.profile_data
      
      expect(data).to include(
        :total_lessons, :total_ratings, :average_rating,
        :member_since, :last_active
      )
    end

    it 'includes correct member since date' do
      data = service.profile_data
      expect(data[:member_since]).to eq(user.created_at)
    end
  end

  describe '#build_activity_feed' do
    before do
      create_list(:lesson_plan, 3, user: user, created_at: 1.day.ago)
    end

    it 'returns activity feed items' do
      feed = service.build_activity_feed
      
      expect(feed).to be_an(Array)
      expect(feed.size).to eq(3)
    end

    it 'includes lesson creation activities' do
      feed = service.build_activity_feed
      
      feed.each do |activity|
        expect(activity).to include(:type, :title, :description, :time, :icon, :color)
        expect(activity[:type]).to eq('lesson_created')
      end
    end

    it 'sorts activities by time descending' do
      feed = service.build_activity_feed
      times = feed.map { |a| a[:time] }
      
      expect(times).to eq(times.sort.reverse)
    end
  end

  describe '#filter_activities' do
    let(:activities) do
      [
        { type: 'lesson_created', title: 'Created lesson' },
        { type: 'lesson_rated', title: 'Received rating' },
        { type: 'lesson_created', title: 'Created another lesson' }
      ]
    end

    it 'returns all activities when filter is blank' do
      filtered = service.filter_activities(activities, nil)
      expect(filtered.size).to eq(3)
      
      filtered = service.filter_activities(activities, '')
      expect(filtered.size).to eq(3)
    end

    it 'filters activities by type' do
      filtered = service.filter_activities(activities, 'lesson_created')
      expect(filtered.size).to eq(2)
      
      filtered.each do |activity|
        expect(activity[:type]).to eq('lesson_created')
      end
    end

    it 'returns empty array for non-matching filter' do
      filtered = service.filter_activities(activities, 'non_existent')
      expect(filtered).to be_empty
    end
  end
end
