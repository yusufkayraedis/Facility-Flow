class MaintenanceRequestsController < ApplicationController
  before_action :set_maintenance_request, only: %i[ show assign resolve reopen ]

  # GET /requests
  def index
    @maintenance_requests = MaintenanceRequest.includes(:facility).order(created_at: :desc)
  end

  # GET /requests/1
  def show
    @technicians = @maintenance_request.technician_options
  end

  # GET /requests/new
  def new
    @maintenance_request = MaintenanceRequest.new
  end

  # POST /requests
  def create
    @maintenance_request = current_user.reported_requests.build(maintenance_request_params)

    if @maintenance_request.save
      redirect_to @maintenance_request, notice: "Request was submitted."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH /requests/1/assign
  def assign
    technician = User.find_by(id: params[:assignee_id])

    if @maintenance_request.assign(technician, by: current_user)
      redirect_to @maintenance_request, notice: "Request was assigned to #{technician.name}."
    else
      redirect_to @maintenance_request, alert: @maintenance_request.errors.full_messages.to_sentence
    end
  end

  # PATCH /requests/1/resolve
  def resolve
    if @maintenance_request.resolve(params[:resolution_note], by: current_user)
      redirect_to @maintenance_request, notice: "Request was marked as resolved."
    else
      redirect_to @maintenance_request, alert: @maintenance_request.errors.full_messages.to_sentence
    end
  end

  # PATCH /requests/1/reopen
  def reopen
    if @maintenance_request.reopen(by: current_user)
      redirect_to @maintenance_request, notice: "Request was reopened."
    else
      redirect_to @maintenance_request, alert: @maintenance_request.errors.full_messages.to_sentence
    end
  end
  
  private
    def set_maintenance_request
      @maintenance_request = MaintenanceRequest.find(params[:id])
    end

    def maintenance_request_params
      params.require(:maintenance_request).permit(:title, :location, :description, :category, :priority, :facility_id)
    end
end