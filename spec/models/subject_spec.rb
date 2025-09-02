require 'rails_helper'

RSpec.describe Subject, type: :model do
  describe 'basic functionality' do
    it 'can be created with valid attributes' do
      subject = Subject.new(
        name: "Mathematics",
        description: "Mathematical concepts and problem solving"
      )
      
      expect(subject).to be_valid
      expect(subject.save).to be true
    end
    
    it 'requires a name' do
      subject = Subject.new(description: "Test description")
      expect(subject).not_to be_valid
      expect(subject.errors[:name]).to be_present
    end
    
    it 'has lesson plans association' do
      subject = create(:subject)
      expect(subject).to respond_to(:lesson_plans)
    end
  end
end
