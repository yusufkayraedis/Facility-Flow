class MaintenanceRequestsController < ApplicationController
  before_action :set_maintenance_request, only: %i[ show ]

  # GET /requests
  def index
    @maintenance_requests = MaintenanceRequest.includes(:facility).order(created_at: :desc)
  end

  # GET /requests/1
  def show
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

  private
    def set_maintenance_request
      @maintenance_request = MaintenanceRequest.find(params[:id])
    end

    def maintenance_request_params
      params.require(:maintenance_request).permit(:title, :location, :description, :category, :priority, :facility_id)
    end
end