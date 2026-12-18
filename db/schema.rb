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

ActiveRecord::Schema[8.1].define(version: 2026_12_19_010000) do
  create_table "daily_quotes", force: :cascade do |t|
    t.text "content", null: false
    t.string "author"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "health_logs", force: :cascade do |t|
    t.integer "user_id", null: false
    t.date "recorded_date", null: false
    t.integer "time_slot", null: false
    t.integer "condition_score", null: false
    t.float "sleep_hours", null: false
    t.text "memo"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "daily_quote_id"
    t.integer "refresh_tip_id"
    t.index ["daily_quote_id"], name: "index_health_logs_on_daily_quote_id"
    t.index ["refresh_tip_id"], name: "index_health_logs_on_refresh_tip_id"
    t.index ["user_id", "recorded_date", "time_slot"], name: "index_health_logs_on_user_id_and_recorded_date_and_time_slot", unique: true
    t.index ["user_id"], name: "index_health_logs_on_user_id"
  end

  create_table "inquiries", force: :cascade do |t|
    t.integer "user_id"
    t.string "email", null: false
    t.string "subject", null: false
    t.text "body", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_inquiries_on_user_id"
  end

  create_table "refresh_tips", force: :cascade do |t|
    t.string "title", null: false
    t.text "description", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "location_code"
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "location_latitude", precision: 10, scale: 6
    t.decimal "location_longitude", precision: 10, scale: 6
    t.string "location_name"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "weather_logs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "location_code"
    t.date "target_date"
    t.integer "time_slot"
    t.string "weather"
    t.float "pressure"
    t.float "temperature"
    t.index ["location_code", "target_date", "time_slot"], name: "index_weather_logs_on_loc_date_slot", unique: true
  end

  add_foreign_key "health_logs", "daily_quotes"
  add_foreign_key "health_logs", "refresh_tips"
  add_foreign_key "health_logs", "users"
  add_foreign_key "inquiries", "users"
end
