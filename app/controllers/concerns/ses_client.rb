# frozen_string_literal: true

module SesClient
  extend ActiveSupport::Concern

  private

  def ses_client
    @ses_client ||= Aws::SES::Client.new(
      region: ENV.fetch("AWS_REGION", "us-east-1"),
      access_key_id: ENV["AWS_ACCESS_KEY_ID"],
      secret_access_key: ENV["AWS_SECRET_ACCESS_KEY"]
    )
  end
end
