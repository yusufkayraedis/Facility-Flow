class SessionsController < ApplicationController
  skip_before_action :require_login

  # GET /login
  def new
  end

  # POST /login
  def create
    user = User.find_by(email: params[:email].to_s.downcase)

    if user&.authenticate(params[:password])
      session[:user_id] = user.id
      redirect_to maintenance_requests_path, notice: "Welcome, #{user.name}!"
    else
      flash.now[:alert] = "Invalid email or password."
      render :new, status: :unprocessable_content
    end
  end

  # DELETE /logout
  def destroy
    session.delete(:user_id)
    redirect_to login_path, notice: "You have been logged out."
  end
end