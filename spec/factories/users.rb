FactoryBot.define do
  factory :user do
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    email { Faker::Internet.unique.email }
    password { 'password123' }
    password_confirmation { 'password123' }
    role { 'teacher' }
    school { Faker::Company.name + " School" }
    region { 'common_core' }

    trait :admin do
      role { 'admin' }
    end

    trait :with_pro_subscription do
      after(:create) do |user|
        create(:subscription, user: user, plan_type: 'pro', status: 'active')
      end
    end

    trait :with_team_subscription do
      after(:create) do |user|
        create(:subscription, user: user, plan_type: 'team', status: 'active')
      end
    end

    trait :with_free_subscription do
      after(:create) do |user|
        create(:subscription, user: user, plan_type: 'free', status: 'active')
      end
    end
  end
end
