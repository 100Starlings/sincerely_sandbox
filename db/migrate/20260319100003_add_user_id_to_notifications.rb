# frozen_string_literal: true

class AddUserIdToNotifications < ActiveRecord::Migration[8.1]
  def change
    add_reference :notifications, :user, foreign_key: true, null: true
  end
end
