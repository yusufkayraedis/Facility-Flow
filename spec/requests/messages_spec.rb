require 'rails_helper'

describe 'Messages' do
  let(:library) { create(:facility) }
  let(:reporter) { create(:user) }
  let!(:ticket) { create(:maintenance_request, facility: library, reporter: reporter) }

  it 'lets the reporter send a message' do
    log_in reporter

    expect {
      post maintenance_request_messages_path(ticket), params: { body: 'It got worse' }
    }.to change(Message, :count).by(1)
    expect(response).to redirect_to(maintenance_request_path(ticket))
  end

  it 'does not let staff of another facility send a message through a direct request' do
    log_in create(:dispatcher)

    expect {
      post maintenance_request_messages_path(ticket), params: { body: 'Hello' }
    }.not_to change(Message, :count)
    expect(response).to redirect_to(maintenance_requests_path)
  end
end