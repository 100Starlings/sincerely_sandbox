# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_21_120000) do
  create_table "notification_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "html_content"
    t.string "name"
    t.string "sender"
    t.string "subject"
    t.integer "template_id"
    t.string "text_content"
    t.string "type"
    t.datetime "updated_at", null: false
  end

  create_table "notifications", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "delivery_attempts"
    t.text "delivery_options"
    t.string "delivery_state"
    t.string "delivery_system"
    t.string "error_message"
    t.string "message_id"
    t.string "notification_type"
    t.string "recipient"
    t.datetime "scheduled_at"
    t.datetime "sent_at"
    t.string "template_id"
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["message_id"], name: "index_notifications_on_message_id"
    t.index ["recipient"], name: "index_notifications_on_recipient"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "sincerely_delivery_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "delivery_event_subtype"
    t.string "delivery_event_type"
    t.string "delivery_system"
    t.string "event_type"
    t.string "message_id"
    t.text "options"
    t.string "recipient"
    t.datetime "timestamp"
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_sincerely_delivery_events_on_created_at"
    t.index ["delivery_system"], name: "index_sincerely_delivery_events_on_delivery_system"
    t.index ["message_id"], name: "index_sincerely_delivery_events_on_message_id"
  end

  create_table "sincerely_engagement_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "delivery_system"
    t.string "event_type"
    t.string "feedback_type"
    t.string "ip_address"
    t.string "link"
    t.string "message_id"
    t.text "options"
    t.string "recipient"
    t.datetime "timestamp"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.index ["created_at"], name: "index_sincerely_engagement_events_on_created_at"
    t.index ["message_id"], name: "index_sincerely_engagement_events_on_message_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.integer "emails_sent_today", default: 0, null: false
    t.string "encrypted_password", default: "", null: false
    t.date "last_reset_date"
    t.integer "ses_verification_status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["ses_verification_status"], name: "index_users_on_ses_verification_status"
  end

  add_foreign_key "notifications", "users"
end
