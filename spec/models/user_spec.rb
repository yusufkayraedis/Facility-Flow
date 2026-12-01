require 'rails_helper'

describe User do
  describe 'validations' do
    it 'is valid as a reporter without a facility' do
      expect(build(:user)).to be_valid
    end

    it 'requires a facility for dispatchers and technicians' do
      dispatcher = build(:dispatcher, facility: nil)
      technician = build(:technician, facility: nil)

      expect(dispatcher).not_to be_valid
      expect(technician).not_to be_valid
    end

    it 'requires a known specialty for technicians' do
      expect(build(:technician, specialty: nil)).not_to be_valid
      expect(build(:technician, specialty: 'magic')).not_to be_valid
    end

    it 'rejects unknown roles' do
      expect(build(:user, role: 'admin')).not_to be_valid
    end

    it 'requires a unique email, ignoring case' do
      create(:user, email: 'amy@example.com')

      expect(build(:user, email: 'AMY@example.com')).not_to be_valid
    end
  end

  describe '#authenticate' do
    it 'accepts the right password and rejects a wrong one' do
      user = create(:user, password: 'secret123')

      expect(user.authenticate('secret123')).to eq(user)
      expect(user.authenticate('wrong')).to be(false)
    end
  end

  describe 'roles' do
    let(:library) { create(:facility) }
    let(:hostel) { create(:facility) }

    it 'treats dispatchers and technicians as staff of their own facility' do
      expect(create(:dispatcher, facility: library).staff_of?(library)).to be(true)
      expect(create(:technician, facility: library).staff_of?(library)).to be(true)
      expect(create(:technician, facility: hostel).staff_of?(library)).to be(false)
    end

    it 'does not treat reporters as staff' do
      expect(create(:user).staff_of?(library)).to be(false)
    end

    it 'knows who the dispatcher of a facility is' do
      expect(create(:dispatcher, facility: library).dispatcher_of?(library)).to be(true)
      expect(create(:technician, facility: library).dispatcher_of?(library)).to be(false)
    end

    it 'describes technicians with their specialty' do
      expect(build(:technician, specialty: 'plumbing').role_label).to eq('plumbing technician')
      expect(build(:dispatcher).role_label).to eq('dispatcher')
    end
  end
end