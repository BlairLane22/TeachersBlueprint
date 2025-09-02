FactoryBot.define do
  factory :collaboration do
    permissions { 'view' }
    status { 'pending' }
    
    association :lesson_plan
    association :user
    association :invited_by, factory: :user

    trait :accepted do
      status { 'accepted' }
    end

    trait :declined do
      status { 'declined' }
    end

    trait :editor do
      permissions { 'edit' }
    end

    trait :admin do
      permissions { 'admin' }
    end
  end
end
