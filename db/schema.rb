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

ActiveRecord::Schema[8.0].define(version: 2025_09_02_023539) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "collaborations", force: :cascade do |t|
    t.bigint "lesson_plan_id", null: false
    t.bigint "user_id", null: false
    t.bigint "invited_by_id", null: false
    t.string "permissions", default: "view", null: false
    t.string "status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invited_by_id"], name: "index_collaborations_on_invited_by_id"
    t.index ["lesson_plan_id"], name: "index_collaborations_on_lesson_plan_id"
    t.index ["permissions"], name: "index_collaborations_on_permissions"
    t.index ["status"], name: "index_collaborations_on_status"
    t.index ["user_id", "lesson_plan_id"], name: "index_collaborations_on_user_id_and_lesson_plan_id", unique: true
    t.index ["user_id"], name: "index_collaborations_on_user_id"
  end

  create_table "curriculum_standards", force: :cascade do |t|
    t.string "name"
    t.string "code"
    t.text "description"
    t.bigint "subject_id", null: false
    t.bigint "grade_level_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["grade_level_id"], name: "index_curriculum_standards_on_grade_level_id"
    t.index ["subject_id"], name: "index_curriculum_standards_on_subject_id"
  end

  create_table "grade_levels", force: :cascade do |t|
    t.string "name"
    t.integer "level"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "lesson_plans", force: :cascade do |t|
    t.string "title"
    t.string "topic"
    t.integer "duration"
    t.text "objectives"
    t.text "materials"
    t.text "activities"
    t.text "assessment"
    t.text "differentiation"
    t.text "notes"
    t.bigint "user_id", null: false
    t.bigint "subject_id", null: false
    t.bigint "grade_level_id", null: false
    t.boolean "public", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "template_type", default: "standard"
    t.string "curriculum_region"
    t.integer "class_size"
    t.text "available_resources"
    t.text "curriculum_standards"
    t.index ["created_at"], name: "index_lesson_plans_on_created_at"
    t.index ["curriculum_region"], name: "index_lesson_plans_on_curriculum_region"
    t.index ["grade_level_id"], name: "index_lesson_plans_on_grade_level_id"
    t.index ["public"], name: "index_lesson_plans_on_public"
    t.index ["subject_id", "grade_level_id"], name: "index_lesson_plans_on_subject_id_and_grade_level_id"
    t.index ["subject_id"], name: "index_lesson_plans_on_subject_id"
    t.index ["template_type"], name: "index_lesson_plans_on_template_type"
    t.index ["user_id"], name: "index_lesson_plans_on_user_id"
  end

  create_table "lesson_reflections", force: :cascade do |t|
    t.bigint "lesson_schedule_id", null: false
    t.integer "engagement_score"
    t.string "participation_level"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lesson_schedule_id"], name: "index_lesson_reflections_on_lesson_schedule_id"
  end

  create_table "lesson_schedules", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "lesson_plan_id", null: false
    t.date "scheduled_date"
    t.time "start_time"
    t.time "end_time"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lesson_plan_id"], name: "index_lesson_schedules_on_lesson_plan_id"
    t.index ["user_id"], name: "index_lesson_schedules_on_user_id"
  end

  create_table "lesson_standards", force: :cascade do |t|
    t.bigint "lesson_plan_id", null: false
    t.bigint "curriculum_standard_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["curriculum_standard_id"], name: "index_lesson_standards_on_curriculum_standard_id"
    t.index ["lesson_plan_id"], name: "index_lesson_standards_on_lesson_plan_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "notifiable_type"
    t.bigint "notifiable_id"
    t.string "title", null: false
    t.text "message", null: false
    t.string "notification_type", null: false
    t.string "icon", default: "fas fa-bell"
    t.string "color", default: "primary"
    t.datetime "read_at"
    t.json "metadata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["notifiable_type", "notifiable_id"], name: "index_notifications_on_notifiable"
    t.index ["notifiable_type", "notifiable_id"], name: "index_notifications_on_notifiable_type_and_notifiable_id"
    t.index ["notification_type"], name: "index_notifications_on_notification_type"
    t.index ["user_id", "created_at"], name: "index_notifications_on_user_id_and_created_at"
    t.index ["user_id", "read_at"], name: "index_notifications_on_user_id_and_read_at"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "ratings", force: :cascade do |t|
    t.bigint "lesson_plan_id", null: false
    t.bigint "user_id", null: false
    t.integer "score"
    t.text "comment"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lesson_plan_id"], name: "index_ratings_on_lesson_plan_id"
    t.index ["user_id", "lesson_plan_id"], name: "index_ratings_on_user_id_and_lesson_plan_id", unique: true
    t.index ["user_id"], name: "index_ratings_on_user_id"
  end

  create_table "subjects", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "subscriptions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "plan_type"
    t.string "status"
    t.datetime "starts_at"
    t.datetime "ends_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "stripe_subscription_id"
    t.index ["user_id"], name: "index_subscriptions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "role", default: "teacher", null: false
    t.string "school"
    t.string "region"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "bio"
    t.text "teaching_subjects"
    t.integer "years_experience"
    t.datetime "last_active_at"
    t.string "stripe_customer_id"
    t.boolean "has_payment_method"
    t.string "last_four"
    t.string "card_brand"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["last_active_at"], name: "index_users_on_last_active_at"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "collaborations", "lesson_plans"
  add_foreign_key "collaborations", "users"
  add_foreign_key "collaborations", "users", column: "invited_by_id"
  add_foreign_key "curriculum_standards", "grade_levels"
  add_foreign_key "curriculum_standards", "subjects"
  add_foreign_key "lesson_plans", "grade_levels"
  add_foreign_key "lesson_plans", "subjects"
  add_foreign_key "lesson_plans", "users"
  add_foreign_key "lesson_reflections", "lesson_schedules"
  add_foreign_key "lesson_schedules", "lesson_plans"
  add_foreign_key "lesson_schedules", "users"
  add_foreign_key "lesson_standards", "curriculum_standards"
  add_foreign_key "lesson_standards", "lesson_plans"
  add_foreign_key "notifications", "users"
  add_foreign_key "ratings", "lesson_plans"
  add_foreign_key "ratings", "users"
  add_foreign_key "subscriptions", "users"
end
