FactoryBot.define do
  factory :notification do
    user
    title { Faker::Lorem.sentence(word_count: 3) }
    message { Faker::Lorem.paragraph }
    notification_type { 'welcome' }
    icon { 'fas fa-bell' }
    color { 'primary' }
    read_at { nil }

    trait :read do
      read_at { 1.hour.ago }
    end

    trait :unread do
      read_at { nil }
    end

    trait :welcome do
      notification_type { 'welcome' }
      title { 'Welcome to Lesson Blueprint!' }
      message { 'Get started by creating your first lesson plan.' }
      icon { 'fas fa-star' }
      color { 'success' }
    end

    trait :lesson_shared do
      notification_type { 'lesson_shared' }
      title { 'Lesson Plan Shared With You' }
      message { 'A lesson plan has been shared with you.' }
      icon { 'fas fa-share-alt' }
      color { 'info' }
      association :notifiable, factory: :lesson_plan
    end

    trait :lesson_rated do
      notification_type { 'lesson_rated' }
      title { 'Your Lesson Plan Was Rated' }
      message { 'Someone rated your lesson plan!' }
      icon { 'fas fa-star' }
      color { 'warning' }
      association :notifiable, factory: :lesson_plan
    end

    trait :collaboration_invite do
      notification_type { 'collaboration_invite' }
      title { 'Collaboration Invitation' }
      message { 'You have been invited to collaborate.' }
      icon { 'fas fa-users' }
      color { 'primary' }
      association :notifiable, factory: :lesson_plan
    end

    trait :subscription_reminder do
      notification_type { 'subscription_reminder' }
      title { 'Upgrade Your Plan' }
      message { 'You are approaching your monthly limit.' }
      icon { 'fas fa-crown' }
      color { 'warning' }
    end
  end
end
