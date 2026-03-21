# frozen_string_literal: true

class MigrateRegisteredEmailsToUsers < ActiveRecord::Migration[8.1]
  def up
    # Migrate existing registered emails to users
    # Note: Users will need to set a password on first login
    execute <<-SQL
      INSERT INTO users (email, ses_verification_status, emails_sent_today, last_reset_date, created_at, updated_at, encrypted_password)
      SELECT email, verification_status, emails_sent_today, last_reset_date, created_at, updated_at, ''
      FROM registered_emails
    SQL

    drop_table :registered_emails
  end

  def down
    create_table :registered_emails do |t|
      t.string :email, null: false
      t.integer :verification_status, default: 0, null: false
      t.integer :emails_sent_today, default: 0, null: false
      t.date :last_reset_date
      t.timestamps
    end

    add_index :registered_emails, :email, unique: true
    add_index :registered_emails, :verification_status

    # Migrate users back to registered_emails
    execute <<-SQL
      INSERT INTO registered_emails (email, verification_status, emails_sent_today, last_reset_date, created_at, updated_at)
      SELECT email, ses_verification_status, emails_sent_today, last_reset_date, created_at, updated_at
      FROM users
    SQL

    drop_table :users
  end
end
