class MailjetWebhooksController < ApplicationController
  include Sincerely::Mixins::Webhooks::MailjetEvents
end
