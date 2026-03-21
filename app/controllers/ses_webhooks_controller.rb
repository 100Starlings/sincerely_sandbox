class SesWebhooksController < ApplicationController
  include Sincerely::Mixins::Webhooks::AwsSesEvents
end
