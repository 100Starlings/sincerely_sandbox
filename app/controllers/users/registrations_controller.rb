# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  def create
    build_resource(sign_up_params)

    resource.save
    yield resource if block_given?

    if resource.persisted?
      resource.verification_required? ? request_verification : redirect_to_sign_in
    else
      clean_up_passwords resource
      set_minimum_password_length
      respond_with resource
    end
  end

  private

  # Doesn't sign in: the user must verify the address first.
  def request_verification
    SesIdentity.new(resource.email).request_verification

    set_flash_message! :notice, :signed_up_but_unconfirmed
    redirect_to pending_verification_path(email: resource.email)
  rescue SesIdentity::Error => e
    # User created but verification failed - delete and show error
    resource.destroy
    redirect_to new_user_registration_path, alert: verification_error_message(e)
  end

  # The message of an AWS error can hold the account id and the IAM user, so only local mode shows it.
  def verification_error_message(error)
    return "Error sending verification email: #{error.message}" if AppConfig.local_mode?

    "Could not send the verification email. Please try again later."
  end

  # The account stays pending: nothing verified the address.
  def redirect_to_sign_in
    redirect_to new_user_session_path, notice: "Account created. You can now sign in."
  end
end
