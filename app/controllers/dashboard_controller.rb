class DashboardController < ApplicationController
  def index
    if user_signed_in?
      @sent_today_count = current_user.sent_today_count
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
