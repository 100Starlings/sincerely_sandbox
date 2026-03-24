class Notification < ApplicationRecord
  include Sincerely::Mixins::NotificationModel

  belongs_to :user, optional: true

  before_create :assign_current_user
  after_commit :increment_user_email_count, on: :update, if: :just_sent?

  private

  def assign_current_user
    self.user ||= Current.user
  end

  # Email was sent when it transitions from "draft" to any other state
  def just_sent?
    saved_change_to_delivery_state? &&
      delivery_state_before_last_save == "draft" &&
      delivery_state != "draft"
  end

  def increment_user_email_count
    user&.increment_email_count!
  end
end
