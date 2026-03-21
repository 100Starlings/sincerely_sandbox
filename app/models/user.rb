# frozen_string_literal: true

class User < ApplicationRecord
  devise :database_authenticatable, :registerable

  enum :ses_verification_status, { pending: 0, verified: 1 }

  validates :email, presence: true, uniqueness: { case_sensitive: false }

  # Rate limiting for daily email sends
  def reset_daily_counter_if_needed
    if last_reset_date.nil? || last_reset_date < Date.current
      update(emails_sent_today: 0, last_reset_date: Date.current)
    end
  end

  def daily_limit
    ENV.fetch('USER_DAILY_EMAIL_LIMIT', 10).to_i
  end

  def daily_limit_exceeded?
    reset_daily_counter_if_needed
    emails_sent_today >= daily_limit
  end

  def increment_email_count!
    reset_daily_counter_if_needed
    increment!(:emails_sent_today)
  end

  def can_send_emails?
    verified? && !daily_limit_exceeded?
  end
end
