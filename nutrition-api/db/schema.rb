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

ActiveRecord::Schema[8.1].define(version: 2026_01_28_203159) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "cube"
  enable_extension "earthdistance"
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pg_trgm"
  enable_extension "pgcrypto"
  enable_extension "unaccent"

  create_table "appointments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.timestamptz "end_time", null: false
    t.uuid "nutritionist_id", null: false
    t.uuid "nutritionist_service_id", null: false
    t.string "patient_email", null: false
    t.string "patient_name", null: false
    t.timestamptz "start_time", null: false
    t.string "status", default: "pending", null: false
    t.string "timezone", default: "UTC", null: false
    t.datetime "updated_at", null: false
    t.index ["nutritionist_id", "start_time"], name: "index_appointments_on_nutritionist_id_and_start_time"
    t.index ["nutritionist_id"], name: "index_appointments_on_nutritionist_id"
    t.index ["nutritionist_service_id"], name: "index_appointments_on_nutritionist_service_id"
    t.index ["patient_email", "nutritionist_id", "nutritionist_service_id", "start_time"], name: "idx_appointments_unique_booking", unique: true
    t.index ["patient_email"], name: "index_appointments_on_patient_email"
    t.index ["status"], name: "index_appointments_on_status"
  end

  create_table "nutritionist_schedules", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.time "end_time_1", null: false
    t.time "end_time_2"
    t.uuid "nutritionist_id", null: false
    t.time "start_time_1", null: false
    t.time "start_time_2"
    t.datetime "updated_at", null: false
    t.integer "week_day", null: false
    t.index ["nutritionist_id", "week_day"], name: "index_nutritionist_schedules_on_nutritionist_id_and_week_day", unique: true
    t.index ["nutritionist_id"], name: "index_nutritionist_schedules_on_nutritionist_id"
  end

  create_table "nutritionist_services", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "duration_minutes", null: false
    t.uuid "nutritionist_id", null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.uuid "service_id", null: false
    t.datetime "updated_at", null: false
    t.index ["nutritionist_id", "service_id"], name: "index_nutritionist_services_on_nutritionist_id_and_service_id", unique: true
    t.index ["nutritionist_id"], name: "index_nutritionist_services_on_nutritionist_id"
    t.index ["service_id"], name: "index_nutritionist_services_on_service_id"
  end

  create_table "nutritionists", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "city", null: false
    t.string "country", null: false
    t.datetime "created_at", null: false
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["latitude", "longitude"], name: "index_nutritionists_on_latitude_and_longitude"
    t.index ["name"], name: "index_nutritionists_on_name", opclass: :gin_trgm_ops, using: :gin
  end

  create_table "service_translations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.virtual "description_search", type: :tsvector, as: "to_tsvector('simple'::regconfig, COALESCE(description, ''::text))", stored: true
    t.string "locale", null: false
    t.string "name", null: false
    t.uuid "service_id", null: false
    t.datetime "updated_at", null: false
    t.index ["description_search"], name: "index_service_translations_on_description_search", using: :gin
    t.index ["name"], name: "index_service_translations_on_name", opclass: :gin_trgm_ops, using: :gin
    t.index ["service_id", "locale"], name: "index_service_translations_on_service_id_and_locale", unique: true
    t.index ["service_id"], name: "index_service_translations_on_service_id"
  end

  create_table "services", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.virtual "description_search", type: :tsvector, as: "to_tsvector('english'::regconfig, COALESCE(description, ''::text))", stored: true
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["description_search"], name: "index_services_on_description_search", using: :gin
    t.index ["name"], name: "index_services_on_name", opclass: :gin_trgm_ops, using: :gin
  end

  add_foreign_key "appointments", "nutritionist_services"
  add_foreign_key "appointments", "nutritionists"
  add_foreign_key "nutritionist_schedules", "nutritionists"
  add_foreign_key "nutritionist_services", "nutritionists"
  add_foreign_key "nutritionist_services", "services"
  add_foreign_key "service_translations", "services"
end
