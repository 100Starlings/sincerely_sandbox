# Sincerely Configuration
# ======================
#
# SANDBOX_MODE controls data filtering:
# - "local": No filtering, see all notifications/events (for local development)
# - anything else or unset: Filter by user email (for public deployment)
#
# Authentication is required in both modes.
#
# EMAIL_PROVIDER chooses the email provider: "ses" (default) or "mailjet" (local mode only).

AppConfig.validate!

# Authentication - required in both modes. The verification is checked here too, not only at
# sign-in: a session started with Mailjet is still valid after switching to SES.
Sincerely.authenticate_with = -> {
  if !user_signed_in?
    redirect_to main_app.new_user_session_path, alert: "Please login to access the dashboard"
  elsif current_user.verification_required?
    redirect_to main_app.pending_verification_path(email: current_user.email),
                alert: "Please verify your email to access the dashboard"
  end
}

# Logout configuration
Sincerely.config.logout_url = "/users/sign_out"
Sincerely.config.logout_label = "Logout"

# Data filtering
if AppConfig.local_mode?
  # Local mode: See all notifications and events
  Sincerely.config.filter_notifications_by = nil
else
  # Public mode: Users only see their own notifications
  Sincerely.config.filter_notifications_by = -> {
    if current_user.present?
      { recipient: current_user.email }
    end
  }
end

# Return navigation
Sincerely.config.return_url = "/"
Sincerely.config.return_label = "Back to Sandbox"
