require 'rails_helper'

RSpec.describe LessonPlan, type: :model do
  describe 'basic functionality' do
    it 'can be created with valid attributes' do
      user = create(:user)
      subject_model = create(:subject)
      grade_level = create(:grade_level)

      lesson_plan = LessonPlan.new(
        title: "Test Lesson",
        topic: "Test Topic",
        duration: 60,
        objectives: "Test objectives",
        activities: "Test activities",
        user: user,
        subject: subject_model,
        grade_level: grade_level
      )

      expect(lesson_plan).to be_valid
      expect(lesson_plan.save).to be true
    end

    it 'requires essential fields' do
      lesson_plan = LessonPlan.new
      expect(lesson_plan).not_to be_valid
      expect(lesson_plan.errors[:title]).to be_present
      expect(lesson_plan.errors[:topic]).to be_present
      expect(lesson_plan.errors[:duration]).to be_present
      expect(lesson_plan.errors[:objectives]).to be_present
      expect(lesson_plan.errors[:activities]).to be_present
    end

    it 'validates duration is positive' do
      user = create(:user)
      subject_model = create(:subject)
      grade_level = create(:grade_level)

      lesson_plan = LessonPlan.new(
        title: "Test",
        topic: "Test",
        duration: 0,
        objectives: "Test",
        activities: "Test",
        user: user,
        subject: subject_model,
        grade_level: grade_level
      )

      expect(lesson_plan).not_to be_valid
      expect(lesson_plan.errors[:duration]).to include("must be greater than 0")
    end
  end

  describe 'scopes' do
    let!(:public_lesson) { create(:lesson_plan, public: true) }
    let!(:private_lesson) { create(:lesson_plan, public: false) }

    it 'returns published lessons' do
      expect(LessonPlan.published).to include(public_lesson)
      expect(LessonPlan.published).not_to include(private_lesson)
    end

    it 'returns private lessons' do
      expect(LessonPlan.private_plans).to include(private_lesson)
      expect(LessonPlan.private_plans).not_to include(public_lesson)
    end
  end

  describe '#average_rating' do
    let(:lesson_plan) { create(:lesson_plan) }

    context 'with no ratings' do
      it 'returns 0' do
        expect(lesson_plan.average_rating).to eq(0)
      end
    end

    context 'with ratings' do
      before do
        create(:rating, lesson_plan: lesson_plan, score: 4)
        create(:rating, lesson_plan: lesson_plan, score: 5)
      end

      it 'returns the average rating' do
        expect(lesson_plan.average_rating).to eq(4.5)
      end
    end
  end

  describe '#difficulty_level' do
    it 'returns correct difficulty for different grade levels' do
      k_lesson = create(:lesson_plan, grade_level: create(:grade_level, level: 0))
      elementary_lesson = create(:lesson_plan, grade_level: create(:grade_level, level: 3))
      middle_lesson = create(:lesson_plan, grade_level: create(:grade_level, level: 7))
      high_lesson = create(:lesson_plan, grade_level: create(:grade_level, level: 10))

      expect(k_lesson.difficulty_level).to eq('Beginner')
      expect(elementary_lesson.difficulty_level).to eq('Elementary')
      expect(middle_lesson.difficulty_level).to eq('Intermediate')
      expect(high_lesson.difficulty_level).to eq('Advanced')
    end
  end
end
