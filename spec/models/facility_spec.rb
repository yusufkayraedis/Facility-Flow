require 'rails_helper'

describe Facility do
  it 'is valid with a name' do
    expect(build(:facility)).to be_valid
  end

  it 'is invalid without a name' do
    facility = build(:facility, name: '')

    expect(facility).not_to be_valid
    expect(facility.errors[:name]).to be_present
  end

  it 'does not allow two facilities with the same name' do
    create(:facility, name: 'University Library')

    expect(build(:facility, name: 'University Library')).not_to be_valid
  end

  describe '#technicians' do
    it 'returns only the technicians of this facility' do
      library = create(:facility)
      technician = create(:technician, facility: library)
      create(:dispatcher, facility: library)
      create(:technician)
      create(:user)

      expect(library.technicians).to eq([technician])
    end
  end
end