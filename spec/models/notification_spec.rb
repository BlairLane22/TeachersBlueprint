require 'rails_helper'

RSpec.describe Notification, type: :model do
  let(:user) { create(:user) }
  let(:lesson_plan) { create(:lesson_plan) }

  describe 'associations' do
    it 'belongs to user' do
      notification = Notification.new(user: user)
      expect(notification.user).to eq(user)
    end

    it 'can belong to a lesson plan' do
      notification = Notification.new(user: user, notifiable: lesson_plan)
      expect(notification.notifiable).to eq(lesson_plan)
    end
  end

  describe 'validations' do
    it 'requires a user' do
      notification = Notification.new(title: 'Test', message: 'Test message')
      expect(notification).not_to be_valid
      expect(notification.errors[:user]).to be_present
    end

    it 'requires a title' do
      notification = Notification.new(user: user, message: 'Test message')
      expect(notification).not_to be_valid
      expect(notification.errors[:title]).to be_present
    end

    it 'requires a message' do
      notification = Notification.new(user: user, title: 'Test')
      expect(notification).not_to be_valid
      expect(notification.errors[:message]).to be_present
    end

    it 'validates notification type' do
      notification = Notification.new(user: user, title: 'Test', message: 'Test', notification_type: 'invalid')
      expect(notification).not_to be_valid
      expect(notification.errors[:notification_type]).to be_present
    end
  end

  describe 'scopes' do
    let!(:read_notification) { create(:notification, user: user, read_at: 1.hour.ago) }
    let!(:unread_notification) { create(:notification, user: user, read_at: nil) }

    it 'returns unread notifications' do
      expect(Notification.unread).to include(unread_notification)
      expect(Notification.unread).not_to include(read_notification)
    end

    it 'returns read notifications' do
      expect(Notification.read).to include(read_notification)
      expect(Notification.read).not_to include(unread_notification)
    end

    it 'returns recent notifications' do
      old_notification = create(:notification, user: user, created_at: 1.month.ago)
      recent_notifications = Notification.recent
      expect(recent_notifications.first.created_at).to be > old_notification.created_at
    end
  end

  describe 'methods' do
    let(:notification) { create(:notification, user: user) }

    it 'marks notification as read' do
      expect(notification.read_at).to be_nil
      notification.mark_as_read!
      expect(notification.read_at).to be_present
      expect(notification.read?).to be true
    end

    it 'checks if notification is unread' do
      expect(notification.unread?).to be true
      notification.mark_as_read!
      expect(notification.unread?).to be false
    end

    it 'returns time ago for display' do
      notification = create(:notification, user: user, created_at: 2.hours.ago)
      expect(notification.time_ago).to include('2 hours')
    end
  end

  describe 'notification creation' do
    it 'creates welcome notification for new users' do
      expect {
        Notification.create_welcome_notification(user)
      }.to change(Notification, :count).by(1)
      
      notification = user.notifications.last
      expect(notification.title).to include('Welcome')
      expect(notification.notification_type).to eq('welcome')
    end

    it 'creates lesson plan shared notification' do
      other_user = create(:user)
      expect {
        Notification.create_lesson_shared_notification(user, lesson_plan, other_user)
      }.to change(Notification, :count).by(1)
      
      notification = user.notifications.last
      expect(notification.title).to include('Shared')
      expect(notification.notification_type).to eq('lesson_shared')
    end
  end
end
