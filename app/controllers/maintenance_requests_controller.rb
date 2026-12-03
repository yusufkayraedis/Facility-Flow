class MaintenanceRequestsController < ApplicationController
  before_action :set_maintenance_request, only: %i[ show assign resolve reopen ]
  before_action :require_reporter, only: %i[ new create ]
  before_action :require_dispatcher, only: %i[ assign ]
  before_action :require_technician, only: %i[ resolve ]

  # GET /requests
  def index
    visible = MaintenanceRequest.visible_to(current_user).includes(:facility)
    @waiting = visible.waiting_for_assignment.order(:created_at) if current_user.dispatcher?
    @maintenance_requests = visible.with_facility(params[:facility_id])
                                   .with_category(params[:category])
                                   .with_priority(params[:priority])
                                   .with_status(params[:status])
                                   .order(created_at: :desc)
    @facilities = current_user.staff? ? [current_user.facility] : Facility.order(:name)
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
      render :new, status: :unprocessable_content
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
    # Users can only open requests they are allowed to see
    def set_maintenance_request
      @maintenance_request = MaintenanceRequest.visible_to(current_user).find_by(id: params[:id])
      redirect_to maintenance_requests_path, alert: "Request not found." if @maintenance_request.nil?
    end

    def require_reporter
      redirect_to maintenance_requests_path, alert: "Only students can submit requests." unless current_user.reporter?
    end

    def require_dispatcher
      redirect_to maintenance_requests_path, alert: "Only the dispatcher can assign requests." unless current_user.dispatcher?
    end

    def require_technician
      redirect_to maintenance_requests_path, alert: "Only technicians can resolve requests." unless current_user.technician?
    end

    def maintenance_request_params
      params.require(:maintenance_request).permit(:title, :location, :description, :category, :priority, :facility_id)
    end
end