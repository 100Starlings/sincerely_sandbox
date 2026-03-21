# Sincerely Configuration
# ======================

# Authentication
# Protect the dashboard with Devise authentication
Sincerely.authenticate_with = -> {
  unless user_signed_in?
    redirect_to main_app.new_user_session_path, alert: "Please login to access the dashboard"
  end
}

# Return navigation
# Shows a discrete footer link to navigate back to the host app
Sincerely.config.return_url = "/"
Sincerely.config.return_label = "Back to Sandbox"

# Logout configuration
# Shows a logout button in the navigation when authentication is configured
Sincerely.config.logout_url = "/users/sign_out"
Sincerely.config.logout_label = "Logout"

# Notification filtering
# Users can only see notifications sent to their own email address
Sincerely.config.filter_notifications_by = -> {
  if current_user.present?
    { recipient: current_user.email }
  end
}
