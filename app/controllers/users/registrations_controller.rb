# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  include SesClient

  def create
    build_resource(sign_up_params)

    resource.save
    yield resource if block_given?

    if resource.persisted?
      # Trigger AWS SES verification
      begin
        trigger_aws_verification(resource.email)
        resource.update!(ses_verification_status: :pending)

        # Don't sign in - user must verify first
        set_flash_message! :notice, :signed_up_but_unconfirmed
        redirect_to pending_verification_path(email: resource.email)
      rescue Aws::SES::Errors::ServiceError => e
        # User created but verification failed - delete and show error
        resource.destroy
        flash[:alert] = "Error sending verification email: #{e.message}"
        redirect_to new_user_registration_path
      end
    else
      clean_up_passwords resource
      set_minimum_password_length
      respond_with resource
    end
  end

  protected

  def after_sign_up_path_for(resource)
    pending_verification_path(email: resource.email)
  end

  private

  def trigger_aws_verification(email)
    ses_client.verify_email_identity(email_address: email)
  end
end
