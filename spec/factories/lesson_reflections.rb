FactoryBot.define do
  factory :lesson_reflection do
    lesson_schedule { nil }
    engagement_score { 1 }
    participation_level { "MyString" }
    notes { "MyText" }
  end
end
