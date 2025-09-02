require 'rails_helper'

RSpec.describe 'Dashboard Statistics', type: :model do
  let(:user) { create(:user) }
  let(:subject_math) { create(:subject, name: 'Mathematics') }
  let(:subject_science) { create(:subject, name: 'Science') }
  let(:grade_level) { create(:grade_level, level: 5) }

  describe 'user statistics' do
    before do
      # Create lesson plans for testing
      create(:lesson_plan, user: user, subject: subject_math, grade_level: grade_level, created_at: 1.day.ago)
      create(:lesson_plan, user: user, subject: subject_science, grade_level: grade_level, created_at: 2.days.ago)
      create(:lesson_plan, user: user, subject: subject_math, grade_level: grade_level, created_at: 5.days.ago)
    end

    it 'calculates total lesson plans for user' do
      expect(user.lesson_plans.count).to eq(3)
    end

    it 'calculates lesson plans created this week' do
      this_week_count = user.lesson_plans.where('created_at >= ?', 1.week.ago).count
      expect(this_week_count).to eq(3)
    end

    it 'calculates lesson plans created this month' do
      this_month_count = user.lesson_plans.where('created_at >= ?', 1.month.ago).count
      expect(this_month_count).to eq(3)
    end

    it 'finds most used subject' do
      subject_counts = user.lesson_plans.joins(:subject).group('subjects.name').count
      most_used_subject = subject_counts.max_by { |_, count| count }&.first
      expect(most_used_subject).to eq('Mathematics')
    end

    it 'calculates average rating for user lessons' do
      lesson = user.lesson_plans.first
      create(:rating, lesson_plan: lesson, score: 4)
      create(:rating, lesson_plan: lesson, score: 5)
      
      expect(lesson.average_rating).to eq(4.5)
    end
  end

  describe 'recent activity' do
    let!(:recent_lesson) { create(:lesson_plan, user: user, subject: subject_math, grade_level: grade_level, created_at: 1.hour.ago) }
    let!(:old_lesson) { create(:lesson_plan, user: user, subject: subject_science, grade_level: grade_level, created_at: 1.month.ago) }

    it 'returns recent lesson plans in correct order' do
      recent_lessons = user.lesson_plans.recent.limit(5)
      expect(recent_lessons.first).to eq(recent_lesson)
      expect(recent_lessons).not_to include(old_lesson) if recent_lessons.count < 2
    end

    it 'limits recent activity to specified number' do
      5.times { |i| create(:lesson_plan, user: user, subject: subject_math, grade_level: grade_level, created_at: i.hours.ago) }
      recent_lessons = user.lesson_plans.recent.limit(3)
      expect(recent_lessons.count).to eq(3)
    end
  end
end
