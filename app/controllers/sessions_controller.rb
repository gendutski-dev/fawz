class SessionsController < ApplicationController
  layout "auth"
  allow_unauthenticated_access only: [ :new, :create ]

  rate_limit to: 10, within: 3.minutes, only: :create,
    with: -> { redirect_to login_path, alert: t("sessions.create.rate_limited") }

  def new
    redirect_to root_path if authenticated?
  end

  def create
    user = User.where(active: true).authenticate_by(
      email_address: params[:email_address].to_s,
      password:      params[:password].to_s
    )

    if user
      redirect_to start_new_session_for(user, remember: params[:remember] == "1")
    else
      flash.now[:alert] = t(".invalid")
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    terminate_session
    redirect_to login_path, status: :see_other
  end
end
