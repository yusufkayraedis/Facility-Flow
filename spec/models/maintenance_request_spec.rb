require 'rails_helper'

describe MaintenanceRequest do
  let(:library) { create(:facility, name: 'University Library') }
  let(:hostel) { create(:facility, name: 'Shaw College Hostel') }
  let(:reporter) { create(:user) }
  let(:ticket) { create(:maintenance_request, facility: library, reporter: reporter) }

  describe 'validations' do
    it 'is valid with all required fields' do
      expect(build(:maintenance_request)).to be_valid
    end

    %i[title location description].each do |field|
      it "is invalid without a #{field}" do
        invalid_request = build(:maintenance_request, field => '')

        expect(invalid_request).not_to be_valid
        expect(invalid_request.errors[field]).to be_present
      end
    end

    it 'is invalid without a facility' do
      expect(build(:maintenance_request, facility: nil)).not_to be_valid
    end

    it 'rejects an unknown category' do
      expect(build(:maintenance_request, category: 'transcripts')).not_to be_valid
    end

    it 'rejects an unknown priority' do
      expect(build(:maintenance_request, priority: 'urgent')).not_to be_valid
    end
  end

  it 'starts in the reported state' do
    expect(ticket.status).to eq('reported')
  end
end