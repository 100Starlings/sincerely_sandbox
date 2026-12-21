# frozen_string_literal: true

# Failed notifications: rejected, bounced or complained. The reason stays out of the log, as it can
# hold the recipient's address. The dashboard shows it.
ActiveSupport::Notifications.subscribe(Sincerely::Mixins::DeliveryFailureEvent::DELIVERY_FAILED_EVENT) do |event|
  Rails.logger.warn("[Sincerely] Notification #{event.payload[:notification_id]} #{event.payload[:state]}")
end
