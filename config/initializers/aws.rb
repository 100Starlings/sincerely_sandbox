# Workaround for SSL certificate verification issues on macOS / Ruby 3.4
# Only use this in development!
if Rails.env.development?
  require "aws-sdk-sesv2"
  require "aws-sdk-sns"

  Aws.config.update(
    http_wire_trace: false,
    ssl_verify_peer: false
  )

  # Patch SNS MessageVerifier to skip SSL certificate validation
  module Aws
    module SNS
      class MessageVerifier
        private

        def https_get(uri, failed_attempts = 0)
          http = Net::HTTP.new(uri.host, uri.port)
          http.use_ssl = true
          http.verify_mode = OpenSSL::SSL::VERIFY_NONE
          http.open_timeout = 5
          http.read_timeout = 5
          response = http.request(Net::HTTP::Get.new(uri))
          if response.code == "200"
            response.body
          else
            raise VerificationError, "Failed to download certificate: #{response.code}"
          end
        rescue StandardError => e
          raise VerificationError, "SSL error fetching certificate: #{e.message}"
        end
      end
    end
  end
end
