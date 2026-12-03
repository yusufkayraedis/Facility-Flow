require 'rails_helper'

describe 'Access to maintenance requests' do
  let(:library) { create(:facility) }
  let(:hostel) { create(:facility) }
  let(:reporter) { create(:user) }
  let(:dispatcher) { create(:dispatcher, facility: library) }
  let(:technician) { create(:technician, facility: library) }
  let!(:ticket) { create(:maintenance_request, facility: library, reporter: reporter) }

  it 'sends visitors who are not logged in to the login page' do
    get maintenance_request_path(ticket)

    expect(response).to redirect_to(login_path)
  end

  it 'lets the dispatcher of the facility view the request' do
    log_in dispatcher
    get maintenance_request_path(ticket)

    expect(response).to have_http_status(:ok)
  end

  it 'hides the request from the dispatcher of another facility, even with a direct URL' do
    log_in create(:dispatcher, facility: hostel)
    get maintenance_request_path(ticket)

    expect(response).to redirect_to(maintenance_requests_path)
    expect(flash[:alert]).to eq('Request not found.')
  end

  it 'hides the request from a technician until it is assigned to them' do
    log_in technician
    get maintenance_request_path(ticket)
    expect(response).to redirect_to(maintenance_requests_path)

    ticket.assign(technician, by: dispatcher)
    get maintenance_request_path(ticket)
    expect(response).to have_http_status(:ok)
  end

  it 'hides the request from other reporters' do
    log_in create(:user)
    get maintenance_request_path(ticket)

    expect(response).to redirect_to(maintenance_requests_path)
  end

  it "only lists requests of the dispatcher's own facility" do
    create(:maintenance_request, facility: hostel, title: 'Leaking tap')
    log_in dispatcher
    get maintenance_requests_path

    expect(response.body).to include(ticket.title)
    expect(response.body).not_to include('Leaking tap')
  end

  it 'does not let a technician assign requests, even their own' do
    ticket.assign(technician, by: dispatcher)
    ticket.resolve('Done', by: technician)
    ticket.reopen(by: reporter)
    log_in technician
    patch assign_maintenance_request_path(ticket), params: { assignee_id: technician.id }

    expect(response).to redirect_to(maintenance_requests_path)
    expect(ticket.reload.status).to eq('reopened')
  end

  it 'does not let a reporter assign a request' do
    log_in reporter
    patch assign_maintenance_request_path(ticket), params: { assignee_id: technician.id }

    expect(response).to redirect_to(maintenance_requests_path)
    expect(ticket.reload.status).to eq('reported')
  end

  it 'does not let staff submit new requests' do
    log_in dispatcher

    expect {
      post maintenance_requests_path,
           params: { maintenance_request: attributes_for(:maintenance_request, facility_id: library.id) }
    }.not_to change(MaintenanceRequest, :count)
  end

  it 'explains why a request that is not resolved cannot be reopened' do
    log_in reporter
    patch reopen_maintenance_request_path(ticket)

    expect(response).to redirect_to(maintenance_request_path(ticket))
    expect(flash[:alert]).to eq('Only resolved requests can be reopened')
  end
end