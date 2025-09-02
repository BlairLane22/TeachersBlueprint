FactoryBot.define do
  factory :rating do
    score { rand(1..5) }
    comment { Faker::Lorem.paragraph }

    association :user
    association :lesson_plan

    trait :excellent do
      score { 5 }
      comment { "Excellent lesson plan! Very well structured and engaging." }
    end

    trait :good do
      score { 4 }
      comment { "Good lesson plan with clear objectives and activities." }
    end

    trait :average do
      score { 3 }
      comment { "Decent lesson plan, could use some improvements." }
    end
  end
end
