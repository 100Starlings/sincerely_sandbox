# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  def create
    email = params[:user][:email]&.downcase&.strip
    user = User.find_by(email: email)

    if user&.verification_required?
      flash[:alert] = "Please verify your email first. If you don't have the AWS verification email, click Check Status."
      redirect_to pending_verification_path(email: user.email)
      return
    end

    super
  end

  protected

  def after_sign_in_path_for(resource)
    "/sincerely"
  end

  def after_sign_out_path_for(resource_or_scope)
    root_path
  end
end
