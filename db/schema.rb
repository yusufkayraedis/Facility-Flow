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

ActiveRecord::Schema[7.1].define(version: 2026_12_04_161420) do
  create_table "facilities", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "maintenance_requests", force: :cascade do |t|
    t.string "title", null: false
    t.string "location", null: false
    t.text "description", null: false
    t.string "category", default: "other", null: false
    t.string "priority", default: "medium", null: false
    t.string "status", default: "reported", null: false
    t.text "resolution_note"
    t.integer "facility_id", null: false
    t.integer "reporter_id", null: false
    t.integer "assignee_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["assignee_id"], name: "index_maintenance_requests_on_assignee_id"
    t.index ["facility_id"], name: "index_maintenance_requests_on_facility_id"
    t.index ["reporter_id"], name: "index_maintenance_requests_on_reporter_id"
  end

  create_table "messages", force: :cascade do |t|
    t.integer "maintenance_request_id", null: false
    t.integer "user_id", null: false
    t.text "body"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["maintenance_request_id"], name: "index_messages_on_maintenance_request_id"
    t.index ["user_id"], name: "index_messages_on_user_id"
  end

  create_table "status_changes", force: :cascade do |t|
    t.integer "maintenance_request_id", null: false
    t.integer "user_id", null: false
    t.string "from_status"
    t.string "to_status"
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["maintenance_request_id"], name: "index_status_changes_on_maintenance_request_id"
    t.index ["user_id"], name: "index_status_changes_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "role", default: "reporter", null: false
    t.string "specialty"
    t.integer "facility_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["facility_id"], name: "index_users_on_facility_id"
  end

  add_foreign_key "maintenance_requests", "facilities"
  add_foreign_key "maintenance_requests", "users", column: "assignee_id"
  add_foreign_key "maintenance_requests", "users", column: "reporter_id"
  add_foreign_key "messages", "maintenance_requests"
  add_foreign_key "messages", "users"
  add_foreign_key "status_changes", "maintenance_requests"
  add_foreign_key "status_changes", "users"
  add_foreign_key "users", "facilities"
end
