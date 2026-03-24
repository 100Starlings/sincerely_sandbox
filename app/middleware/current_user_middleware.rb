# frozen_string_literal: true

# Middleware to set Current.user for all requests including engine controllers
class CurrentUserMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    # Get user from Warden (Devise)
    if (warden = env["warden"]) && (user = warden.user)
      Current.user = user
    end

    @app.call(env)
  ensure
    Current.reset
  end
end
