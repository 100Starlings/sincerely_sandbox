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
    terraform: "https://github.com/100starlings/sincerely_sandbox/tree/main/terraform"
  }.freeze

  # Engine configuration
  ENGINE_PATH = "/sincerely"

  class << self
    def local_mode?
      ENV["SANDBOX_MODE"] == "local"
    end
  end
end
