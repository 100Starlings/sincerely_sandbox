class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications do |t|
      t.string   :recipient
      t.string   :notification_type
      t.text     :delivery_options
      t.string   :delivery_system
      t.string   :delivery_state
      t.string   :template_id
      t.datetime :sent_at
      t.datetime :scheduled_at
      t.integer  :delivery_attempts
      t.string   :message_id
      t.string   :error_message

      t.timestamps
    end

    add_index :notifications, :recipient
  end
end
