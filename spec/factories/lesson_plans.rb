FactoryBot.define do
  factory :lesson_plan do
    title { Faker::Lorem.words(number: 3).join(' ').titleize }
    topic { Faker::Lorem.words(number: 2).join(' ').titleize }
    duration { [30, 45, 60, 90].sample }
    objectives { "Students will be able to:\n• Understand key concepts\n• Apply knowledge to real situations\n• Demonstrate learning through activities" }
    materials { "• Whiteboard\n• Student notebooks\n• Handouts\n• Calculator (if needed)" }
    activities { "1. Introduction (10 min)\n2. Guided practice (20 min)\n3. Independent work (25 min)\n4. Wrap-up (5 min)" }
    assessment { "• Exit ticket\n• Observation during activities\n• Quick quiz next class" }
    differentiation { "• Visual aids for struggling learners\n• Extension activities for advanced students\n• ESL support materials" }
    notes { "Remember to check for understanding frequently. Have backup activities ready." }
    public { false }
    template_type { 'standard' }
    curriculum_region { 'common_core' }
    class_size { rand(15..30) }

    association :user
    association :subject
    association :grade_level

    trait :public do
      public { true }
    end

    trait :with_ratings do
      after(:create) do |lesson_plan|
        3.times do
          create(:rating, lesson_plan: lesson_plan)
        end
      end
    end
  end
end
