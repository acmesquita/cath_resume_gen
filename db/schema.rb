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

ActiveRecord::Schema[8.1].define(version: 2026_03_24_240001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "resume_layouts", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.jsonb "schema", default: {}, null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_resume_layouts_on_active"
  end

  create_table "resume_views", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "resume_id", null: false
    t.datetime "updated_at", null: false
    t.index ["resume_id", "created_at"], name: "index_resume_views_on_resume_id_and_created_at"
    t.index ["resume_id"], name: "index_resume_views_on_resume_id"
  end

  create_table "resumes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "field_values", default: {}, null: false
    t.jsonb "field_visibility", default: {}, null: false
    t.boolean "published", default: false, null: false
    t.bigint "resume_layout_id", null: false
    t.string "slug"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["resume_layout_id"], name: "index_resumes_on_resume_layout_id"
    t.index ["slug"], name: "index_resumes_on_slug", unique: true
    t.index ["user_id"], name: "index_resumes_on_user_id", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "resume_views", "resumes"
  add_foreign_key "resumes", "resume_layouts"
  add_foreign_key "resumes", "users"
end
