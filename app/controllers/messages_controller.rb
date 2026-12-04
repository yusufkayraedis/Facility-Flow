class MessagesController < ApplicationController
  # POST /requests/1/messages
  def create
    maintenance_request = MaintenanceRequest.visible_to(current_user).find_by(id: params[:maintenance_request_id])
    if maintenance_request.nil?
      redirect_to maintenance_requests_path, alert: "Request not found."
      return
    end

    message = maintenance_request.messages.build(user: current_user, body: params[:body])
    if message.save
      redirect_to maintenance_request, notice: "Message sent."
    else
      redirect_to maintenance_request, alert: message.errors.full_messages.to_sentence
    end
  end
end