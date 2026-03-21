# frozen_string_literal: true

class VerificationsController < ApplicationController
  include SesClient

  def pending
    @email = params[:email]
    @user = User.find_by(email: @email) if @email.present?

    redirect_to new_user_session_path, alert: "Email not found." unless @user
  end

  def check_status
    email = params[:email]&.downcase&.strip
    @user = User.find_by(email: email)

    unless @user
      redirect_to new_user_registration_path, alert: "Email not found. Please register."
      return
    end

    check_verification_status(@user)

    if @user.verified?
      redirect_to new_user_session_path, notice: "Email verified! You can now login."
    else
      redirect_to pending_verification_path(email: @user.email),
                  alert: "Email not verified yet. Please check your inbox."
    end
  end

  private

  def check_verification_status(user)
    return if user.verified?

    resp = ses_client.get_identity_verification_attributes(
      identities: [user.email]
    )
    status = resp.verification_attributes[user.email]&.verification_status

    user.update!(ses_verification_status: :verified) if status == "Success"
  rescue Aws::SES::Errors::ServiceError => e
    Rails.logger.error("SES verification check failed for #{user.email}: #{e.message}")
    # Don't raise - let the user retry later
  end

end
