FactoryBot.define do
  factory :subscription do
    plan_type { 'free' }
    status { 'active' }
    starts_at { Time.current }
    ends_at { 1.year.from_now }

    association :user

    trait :pro do
      plan_type { 'pro' }
      ends_at { 1.month.from_now }
    end

    trait :team do
      plan_type { 'team' }
      ends_at { 1.month.from_now }
    end

    trait :expired do
      status { 'inactive' }
      ends_at { 1.month.ago }
    end

    trait :cancelled do
      status { 'cancelled' }
      ends_at { Time.current }
    end
  end
end
