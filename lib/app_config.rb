# frozen_string_literal: true

# Application configuration constants
# These values are used throughout the sandbox UI

module AppConfig
  APP_NAME = "Sincerely Sandbox"
  APP_DESCRIPTION = "Test environment and documentation for the Sincerely engine."

  # External links
  LINKS = {
    github: "https://github.com/100starlings/sincerely",
    github_sandbox: "https://github.com/100starlings/sincerely_sandbox",
    landing_page: "https://100starlings.github.io/sincerely/",
    rubygems: "https://rubygems.org/gems/sincerely",
    terraform: "https://github.com/100starlings/sincerely_sandbox/tree/main/terraform",
    sms_guide: "https://github.com/100starlings/sincerely/blob/main/docs/sms.md"
  }.freeze

  # Engine configuration
  ENGINE_PATH = "/sincerely"

  EMAIL_PROVIDERS = { "ses" => "Amazon SES", "mailjet" => "Mailjet" }.freeze

  class << self
    def local_mode?
      ENV["SANDBOX_MODE"] == "local"
    end

    def email_provider
      ENV["EMAIL_PROVIDER"].presence || "ses"
    end

    def email_provider_name
      EMAIL_PROVIDERS.fetch(email_provider)
    end

    def ses?
      email_provider == "ses"
    end

    def mailjet?
      email_provider == "mailjet"
    end

    # An empty variable, as in "USER_DAILY_EMAIL_LIMIT=", means the default.
    def user_daily_limit
      (ENV["USER_DAILY_EMAIL_LIMIT"].presence || 10).to_i
    end

    def app_daily_limit
      (ENV["APP_DAILY_EMAIL_LIMIT"].presence || 200).to_i
    end

    # config/sincerely.yml has the same default.
    def aws_region
      ENV["AWS_REGION"].presence || "us-east-1"
    end

    # Stops the boot when the environment asks for something the sandbox does not support.
    def validate!
      unless EMAIL_PROVIDERS.key?(email_provider)
        raise ArgumentError, "Unknown EMAIL_PROVIDER #{email_provider.inspect}. Use: #{EMAIL_PROVIDERS.keys.join(", ")}."
      end

      if mailjet? && !local_mode?
        raise ArgumentError, "EMAIL_PROVIDER=mailjet is only available in local mode. Set SANDBOX_MODE=local too."
      end
    end
  end
end
