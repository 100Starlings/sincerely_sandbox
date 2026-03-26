class DashboardController < ApplicationController
  def index
    @local_mode = ENV["SANDBOX_MODE"] == "local"

    if user_signed_in?
      @emails_sent_today = current_user.emails_sent_last_24h
      @daily_limit = current_user.daily_limit
    end
  end
end
