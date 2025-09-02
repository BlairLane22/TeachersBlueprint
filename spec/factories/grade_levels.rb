FactoryBot.define do
  factory :grade_level do
    sequence(:level) { |n| n % 13 }
    name { "Grade #{level}" }
    description { "Grade level description" }

    trait :kindergarten do
      name { 'Kindergarten' }
      level { 0 }
    end

    trait :elementary do
      name { "Grade #{rand(1..5)}" }
      level { rand(1..5) }
    end

    trait :middle_school do
      name { "Grade #{rand(6..8)}" }
      level { rand(6..8) }
    end

    trait :high_school do
      name { "Grade #{rand(9..12)}" }
      level { rand(9..12) }
    end
  end
end
