require 'rails_helper'

describe MaintenanceRequest do
  let(:library) { create(:facility, name: 'University Library') }
  let(:hostel) { create(:facility, name: 'Shaw College Hostel') }
  let(:reporter) { create(:user) }
  let(:dispatcher) { create(:dispatcher, facility: library) }
  let(:electrician) { create(:technician, facility: library, specialty: 'electrical') }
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

  describe '#assign' do
    it 'lets the dispatcher assign a reported request to a technician' do
      expect(ticket.assign(electrician, by: dispatcher)).to be(true)
      expect(ticket.reload.status).to eq('assigned')
      expect(ticket.assignee).to eq(electrician)
    end

    it 'does not let a technician assign requests' do
      expect(ticket.assign(electrician, by: electrician)).to be(false)
      expect(ticket.reload.status).to eq('reported')
    end

    it 'does not let the dispatcher of another facility assign it' do
      other_dispatcher = create(:dispatcher, facility: hostel)

      expect(ticket.assign(electrician, by: other_dispatcher)).to be(false)
    end

    it 'does not let a reporter assign it' do
      expect(ticket.assign(electrician, by: reporter)).to be(false)
    end

    it 'only assigns to technicians of the same facility' do
      hostel_technician = create(:technician, facility: hostel)

      expect(ticket.assign(hostel_technician, by: dispatcher)).to be(false)
      expect(ticket.assign(dispatcher, by: dispatcher)).to be(false)
      expect(ticket.errors[:assignee]).to be_present
    end

    it 'does not assign a request that is already assigned' do
      ticket.assign(electrician, by: dispatcher)

      expect(ticket.assign(electrician, by: dispatcher)).to be(false)
    end
  end

  describe '#resolve' do
    before { ticket.assign(electrician, by: dispatcher) }

    it 'lets the assigned technician resolve it with a note' do
      expect(ticket.resolve('Replaced the bulb', by: electrician)).to be(true)
      expect(ticket.reload.status).to eq('resolved')
      expect(ticket.resolution_note).to eq('Replaced the bulb')
    end

    it 'requires a resolution note' do
      expect(ticket.resolve('', by: electrician)).to be(false)
      expect(ticket.errors[:resolution_note]).to be_present
      expect(ticket.reload.status).to eq('assigned')
    end

    it 'does not let another technician resolve it' do
      plumber = create(:technician, facility: library, specialty: 'plumbing')

      expect(ticket.resolve('Done', by: plumber)).to be(false)
    end

    it 'does not let the dispatcher resolve it' do
      expect(ticket.resolve('Done', by: dispatcher)).to be(false)
    end
  end

  it 'cannot resolve a request that is not assigned yet' do
    expect(ticket.resolve('Done', by: electrician)).to be(false)
  end

  describe '#technician_options' do
    it 'lists technicians whose specialty matches the category first' do
      alice = create(:technician, facility: library, name: 'Alice', specialty: 'plumbing')
      zoe = create(:technician, facility: library, name: 'Zoe', specialty: 'electrical')

      expect(ticket.technician_options).to eq([zoe, alice])
    end
  end

  describe 'status history' do
    it 'records every status change with who made it and a note' do
      ticket.assign(electrician, by: dispatcher)
      ticket.resolve('Fixed the wiring', by: electrician)

      expect(ticket.status_changes.map(&:to_status)).to eq(%w[reported assigned resolved])
      expect(ticket.status_changes.second.note).to eq("Assigned to #{electrician.name}")
      expect(ticket.status_changes.last.user).to eq(electrician)
      expect(ticket.status_changes.last.note).to eq('Fixed the wiring')
    end
  end


  describe '#reopen' do
    before do
      ticket.assign(electrician, by: dispatcher)
      ticket.resolve('Replaced the bulb', by: electrician)
    end

    it 'lets the original reporter reopen a resolved request' do
      expect(ticket.reopen(by: reporter)).to be(true)
      expect(ticket.reload.status).to eq('reopened')
    end

    it 'does not let another reporter reopen it' do
      expect(ticket.reopen(by: create(:user))).to be(false)
      expect(ticket.reload.status).to eq('resolved')
    end

    it 'does not let staff reopen it' do
      expect(ticket.reopen(by: electrician)).to be(false)
      expect(ticket.reopen(by: dispatcher)).to be(false)
    end

    it 'goes back to the dispatcher, who can assign it again' do
      ticket.reopen(by: reporter)

      expect(ticket.assignable?).to be(true)
      expect(ticket.assign(electrician, by: dispatcher)).to be(true)
    end
  end

  describe '.visible_to' do
    before do
      ticket
      create(:maintenance_request, facility: hostel)
    end

    it 'shows the dispatcher every request of their own facility' do
      expect(MaintenanceRequest.visible_to(dispatcher)).to contain_exactly(ticket)
    end

    it 'shows a technician only the requests assigned to them' do
      expect(MaintenanceRequest.visible_to(electrician)).to be_empty

      ticket.assign(electrician, by: dispatcher)

      expect(MaintenanceRequest.visible_to(electrician)).to contain_exactly(ticket)
    end

    it 'shows reporters only their own requests' do
      expect(MaintenanceRequest.visible_to(reporter)).to contain_exactly(ticket)
    end
  end


  describe 'filters' do
    let!(:light) { create(:maintenance_request, facility: library, category: 'electrical', priority: 'high') }
    let!(:leak) { create(:maintenance_request, facility: hostel, category: 'plumbing', priority: 'low') }

    it 'filters by facility' do
      expect(MaintenanceRequest.with_facility(library.id)).to contain_exactly(light)
    end

    it 'filters by category' do
      expect(MaintenanceRequest.with_category('plumbing')).to contain_exactly(leak)
    end

    it 'filters by priority' do
      expect(MaintenanceRequest.with_priority('high')).to contain_exactly(light)
    end

    it 'filters by status' do
      light.assign(electrician, by: dispatcher)

      expect(MaintenanceRequest.with_status('assigned')).to contain_exactly(light)
    end

    it 'ignores a blank filter' do
      expect(MaintenanceRequest.with_status('')).to contain_exactly(light, leak)
    end

    it 'finds the requests waiting for the dispatcher' do
      light.assign(electrician, by: dispatcher)

      expect(MaintenanceRequest.waiting_for_assignment).to contain_exactly(leak)
    end
  end
end