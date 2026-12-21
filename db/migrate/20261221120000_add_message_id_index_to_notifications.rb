# frozen_string_literal: true

# Delivery events look notifications up by message_id.
class AddMessageIdIndexToNotifications < ActiveRecord::Migration[8.1]
  def change
    add_index :notifications, :message_id
  end
end
