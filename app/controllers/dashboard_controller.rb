class DashboardController < ApplicationController
  def index
    if user_signed_in?
      @sent_today_count = current_user.sent_today_count
      @daily_limit = current_user.daily_limit
    end
  end
end
