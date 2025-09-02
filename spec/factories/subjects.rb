FactoryBot.define do
  factory :subject do
    sequence(:name) { |n| "Subject #{n}" }
    description { Faker::Lorem.paragraph }

    trait :mathematics do
      name { 'Mathematics' }
      description { 'Mathematical concepts and problem-solving skills' }
    end

    trait :science do
      name { 'Science' }
      description { 'Scientific inquiry and understanding of natural phenomena' }
    end

    trait :english do
      name { 'English Language Arts' }
      description { 'Reading, writing, speaking, and listening skills' }
    end
  end
end
