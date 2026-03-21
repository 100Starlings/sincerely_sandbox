# frozen_string_literal: true

class DeviseCreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      ## Database authenticatable
      t.string :email,              null: false, default: ""
      t.string :encrypted_password, null: false, default: ""

      ## SES Verification
      t.integer :ses_verification_status, default: 0, null: false

      ## Rate limiting
      t.integer :emails_sent_today, default: 0, null: false
      t.date :last_reset_date

      t.timestamps null: false
    end

    add_index :users, :email, unique: true
    add_index :users, :ses_verification_status
  end
end
