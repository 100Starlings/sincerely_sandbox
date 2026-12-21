# frozen_string_literal: true

class User < ApplicationRecord
  devise :database_authenticatable, :registerable

  has_many :notifications, dependent: :nullify

  enum :ses_verification_status, { pending: 0, verified: 1 }

  # Also applies to User.find_by(email:).
  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: { case_sensitive: false }

  # Only SES verifies addresses. With Mailjet, a pending account can sign in and send.
  def verification_required?
    pending? && AppConfig.ses?
  end

  # Returns :verified, :pending or :requested. Raises SesIdentity::Error when AWS can't answer.
  def check_verification
    return :verified if verified?

    SesIdentity.new(email).check_verification.tap { |result| verified! if result == :verified }
  end

  # Query-based rate limiting (uses actual notification data)
  def sent_today_count
    notifications.sent_today.count
  end

  def daily_limit
    AppConfig.user_daily_limit
  end

  def daily_limit_exceeded?
    sent_today_count >= daily_limit
  end
end
