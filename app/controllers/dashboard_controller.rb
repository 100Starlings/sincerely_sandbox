class DashboardController < ApplicationController
  def index
    @local_mode = ENV["SANDBOX_MODE"] == "local"

    if user_signed_in?
      current_user.reset_daily_counter_if_needed
      @emails_sent_today = current_user.emails_sent_today
      @daily_limit = current_user.daily_limit
    end
  end
end
