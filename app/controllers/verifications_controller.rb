# frozen_string_literal: true

class VerificationsController < ApplicationController
  before_action :require_ses
  before_action :authenticate_user!, only: [ :verify_additional_email ]
  before_action :require_local_mode, only: [ :verify_additional_email ]

  def pending
    user = User.find_by(email: params[:email])
    return redirect_to new_user_session_path, alert: "Email not found." unless user
    return redirect_to_verified if user.verified?

    @email = user.email
  end

  def check_status
    user = User.find_by(email: params[:email])
    return redirect_to new_user_registration_path, alert: "Email not found. Please register." unless user

    case user.check_verification
    when :verified
      redirect_to_verified
    when :requested
      redirect_to_pending user, notice: "AWS is sending a verification email. Please check your inbox."
    when :pending
      redirect_to_pending user, alert: "Email not verified yet. Please check your inbox."
    end
  rescue SesIdentity::Error
    redirect_to_pending user, alert: "Could not check the verification with AWS. Check your AWS settings and try again."
  end

  def verify_additional_email
    email = params[:email]&.downcase&.strip
    return redirect_to root_path, alert: "Email is required." if email.blank?
    return redirect_to root_path, alert: "Invalid email format." unless email.match?(URI::MailTo::EMAIL_REGEXP)

    SesIdentity.new(email).request_verification
    redirect_to root_path, notice: "Verification email sent to #{email}. Check inbox to confirm."
  rescue SesIdentity::Error => e
    redirect_to root_path, alert: "Failed to send verification: #{e.message}"
  end

  private

  # The user may already be signed in, with an account created with Mailjet.
  def redirect_to_verified
    return redirect_to root_path, notice: "Email verified!" if user_signed_in?

    redirect_to new_user_session_path, notice: "Email verified! You can now login."
  end

  def redirect_to_pending(user, **flash)
    redirect_to pending_verification_path(email: user.email), **flash
  end

  def require_ses
    redirect_to root_path, alert: "Email verification is only used with Amazon SES." unless AppConfig.ses?
  end

  def require_local_mode
    redirect_to root_path, alert: "This feature is only available in local mode." unless AppConfig.local_mode?
  end
end
