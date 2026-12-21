# frozen_string_literal: true

class User < ApplicationRecord
  devise :database_authenticatable, :registerable

  enum :ses_verification_status, { pending: 0, verified: 1 }

  validates :email, presence: true, uniqueness: { case_sensitive: false }

  # Returns :verified, :pending or :requested. Raises SesIdentity::Error when AWS can't answer.
  def check_verification
    return :verified if verified?

    SesIdentity.new(email).check_verification.tap { |result| verified! if result == :verified }
  end

  # Query-based rate limiting (uses actual notification data)
  def emails_sent_today
    Notification.where(user: self)
                .where("created_at >= ?", Time.current.beginning_of_day)
                .where.not(delivery_state: "draft")
                .count
  end

  def daily_limit
    ENV.fetch("USER_DAILY_EMAIL_LIMIT", 10).to_i
  end

  def daily_limit_exceeded?
    emails_sent_today >= daily_limit
  end
end
