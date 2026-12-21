# frozen_string_literal: true

# An email address as Amazon SES knows it. SES sends the verification email itself, and tells
# whether the address was verified.
class SesIdentity
  # AWS refused the call, could not be reached or is not configured.
  class Error < StandardError; end

  AWS_ERRORS = [
    Aws::SES::Errors::ServiceError, Aws::Errors::MissingCredentialsError, Aws::Errors::MissingRegionError,
    Aws::Errors::InvalidRegionError, Seahorse::Client::NetworkingError
  ].freeze
  private_constant :AWS_ERRORS

  def initialize(email)
    @email = email
  end

  def request_verification
    call_ses { |client| client.verify_email_identity(email_address: @email) }
  end

  # Returns :verified, :pending or :requested. Asks for the verification when there is none in
  # progress: the account may have been created with Mailjet, or its request may have expired.
  def check_verification
    case verification_status
    when "Success" then :verified
    when "Pending" then :pending
    else
      request_verification
      :requested
    end
  end

  private

  def verification_status
    response = call_ses { |client| client.get_identity_verification_attributes(identities: [ @email ]) }
    response.verification_attributes[@email]&.verification_status
  end

  # The log has only the class: the message of an AWS error can hold the address.
  def call_ses
    yield Aws::SES::Client.new(
      region: ENV["AWS_REGION"].presence || "us-east-1",
      access_key_id: ENV["AWS_ACCESS_KEY_ID"],
      secret_access_key: ENV["AWS_SECRET_ACCESS_KEY"]
    )
  rescue *AWS_ERRORS => e
    Rails.logger.error("SES identity call failed (#{e.class})")
    raise Error, e.message
  end
end
