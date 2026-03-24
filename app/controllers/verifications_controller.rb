# frozen_string_literal: true

class VerificationsController < ApplicationController
  include SesClient

  before_action :authenticate_user!, only: [:verify_additional_email]
  before_action :require_local_mode, only: [:verify_additional_email]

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

  # Verify additional emails in SES (local mode only)
  # This allows sending to more recipients without creating accounts
  def verify_additional_email
    email = params[:email]&.downcase&.strip

    if email.blank?
      redirect_to root_path, alert: "Email is required."
      return
    end

    unless email.match?(URI::MailTo::EMAIL_REGEXP)
      redirect_to root_path, alert: "Invalid email format."
      return
    end

    begin
      ses_client.verify_email_identity(email_address: email)
      redirect_to root_path, notice: "Verification email sent to #{email}. Check inbox to confirm."
    rescue Aws::SES::Errors::ServiceError => e
      Rails.logger.error("SES verify_email_identity failed for #{email}: #{e.message}")
      redirect_to root_path, alert: "Failed to send verification: #{e.message}"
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

  def require_local_mode
    unless ENV["SANDBOX_MODE"] == "local"
      redirect_to root_path, alert: "This feature is only available in local mode."
    end
  end
end
