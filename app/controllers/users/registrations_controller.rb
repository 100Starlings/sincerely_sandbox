# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  def create
    build_resource(sign_up_params)

    resource.save
    yield resource if block_given?

    if resource.persisted?
      request_verification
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
    redirect_to new_user_registration_path, alert: "Error sending verification email: #{e.message}"
  end
end
