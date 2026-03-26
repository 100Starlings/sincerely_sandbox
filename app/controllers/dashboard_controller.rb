class DashboardController < ApplicationController
  def index
    @local_mode = ENV["SANDBOX_MODE"] == "local"

    if user_signed_in?
      @emails_sent_today = current_user.emails_sent_today
      @daily_limit = current_user.daily_limit
      @resets_in = time_until_reset
    end
  end

  private

  def time_until_reset
    seconds = Time.current.end_of_day - Time.current
    hours = (seconds / 3600).to_i
    minutes = ((seconds % 3600) / 60).to_i

    if hours > 0
      "#{hours}h #{minutes}m"
    else
      "#{minutes}m"
    end
  end
end
