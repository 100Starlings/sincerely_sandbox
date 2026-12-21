class Notification < ApplicationRecord
  include Sincerely::Mixins::NotificationModel

  belongs_to :user, optional: true

  # Before the validation, which checks the user's limit.
  before_validation :assign_current_user, on: :create
  validate :check_send_limits, on: :create

  # App-wide rate limiting
  def self.app_emails_sent_today
    where("created_at >= ?", Time.current.beginning_of_day)
      .where.not(delivery_state: "draft")
      .count
  end

  def self.app_daily_limit
    ENV.fetch("APP_DAILY_EMAIL_LIMIT", 200).to_i
  end

  def self.app_daily_limit_exceeded?
    app_emails_sent_today >= app_daily_limit
  end

  private

  def assign_current_user
    self.user ||= Current.user
  end

  def check_send_limits
    # Check app-wide limit first
    if self.class.app_daily_limit_exceeded?
      errors.add(:base, "Sandbox daily limit reached (#{self.class.app_daily_limit} emails/day). Try again tomorrow.")
      return
    end

    # User-specific checks
    return unless user

    unless user.verified?
      errors.add(:base, "Your email is not verified. Please verify it before sending.")
      return
    end

    if user.daily_limit_exceeded?
      errors.add(:base, "Your daily limit reached (#{user.daily_limit} emails/day). Try again later.")
    end
  end
end
