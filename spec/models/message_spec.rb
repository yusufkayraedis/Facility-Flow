require 'rails_helper'

describe Message do
  let(:library) { create(:facility) }
  let(:reporter) { create(:user) }
  let(:dispatcher) { create(:dispatcher, facility: library) }
  let(:technician) { create(:technician, facility: library) }
  let(:ticket) { create(:maintenance_request, facility: library, reporter: reporter) }

  def message_from(user, body: 'Which table is it?')
    Message.new(maintenance_request: ticket, user: user, body: body)
  end

  it 'can be written by the student who reported the request' do
    expect(message_from(reporter)).to be_valid
  end

  it 'can be written by the dispatcher of the facility' do
    expect(message_from(dispatcher)).to be_valid
  end

  it 'can be written by a technician only after the request is assigned to them' do
    expect(message_from(technician)).not_to be_valid

    ticket.assign(technician, by: dispatcher)

    expect(message_from(technician)).to be_valid
  end

  it 'cannot be written by another student' do
    expect(message_from(create(:user))).not_to be_valid
  end

  it 'cannot be written by staff of another facility' do
    expect(message_from(create(:dispatcher))).not_to be_valid
  end

  it 'needs a body' do
    expect(message_from(reporter, body: '')).not_to be_valid
  end

  it 'shows up in the request history together with status changes, in order' do
    message_from(dispatcher).save!
    ticket.assign(technician, by: dispatcher)

    expect(ticket.timeline.map(&:class)).to eq([StatusChange, Message, StatusChange])
  end
end