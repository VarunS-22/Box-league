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

ActiveRecord::Schema[8.1].define(version: 2026_12_05_223107) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "availabilities", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.uuid "player_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["player_id"], name: "index_availabilities_on_player_id"
    t.index ["starts_at", "id"], name: "index_availabilities_on_starts_at_and_id"
  end

  create_table "boxes", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "name", null: false
    t.uuid "league_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["league_id", "name"], name: "index_boxes_on_league_id_and_name", unique: true
  end

  create_table "leagues", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "name", null: false
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.string "match_format", default: "best_of_5", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["starts_on", "id"], name: "index_leagues_on_starts_on_and_id"
  end

  create_table "matches", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.datetime "scheduled_at"
    t.string "status", null: false
    t.datetime "score_entered_at"
    t.datetime "score_confirmed_at"
    t.integer "game_1_player_one"
    t.integer "game_1_player_two"
    t.integer "game_2_player_one"
    t.integer "game_2_player_two"
    t.integer "game_3_player_one"
    t.integer "game_3_player_two"
    t.integer "game_4_player_one"
    t.integer "game_4_player_two"
    t.integer "game_5_player_one"
    t.integer "game_5_player_two"
    t.uuid "box_id", null: false
    t.uuid "player_one_id", null: false
    t.uuid "player_two_id", null: false
    t.uuid "score_entered_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["box_id"], name: "index_matches_on_box_id"
    t.index ["player_one_id"], name: "index_matches_on_player_one_id"
    t.index ["player_two_id"], name: "index_matches_on_player_two_id"
    t.index ["scheduled_at", "id"], name: "index_matches_on_scheduled_at_nulls_last_and_id"
    t.index ["score_entered_by_id"], name: "index_matches_on_score_entered_by_id"
  end

  create_table "memberships", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.uuid "box_id", null: false
    t.uuid "player_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["box_id", "player_id"], name: "index_memberships_on_box_id_and_player_id", unique: true
    t.index ["player_id"], name: "index_memberships_on_player_id"
  end

  create_table "player_lockouts", id: :uuid, default: nil, force: :cascade do |t|
    t.string "key", null: false
    t.datetime "deadline", null: false
    t.datetime "email_last_sent"
  end

  create_table "player_login_failures", id: :uuid, default: nil, force: :cascade do |t|
    t.integer "number", default: 1, null: false
  end

  create_table "player_password_hashes", id: :uuid, default: nil, force: :cascade do |t|
    t.string "password_hash", null: false
  end

  create_table "player_password_reset_keys", id: :uuid, default: nil, force: :cascade do |t|
    t.string "key", null: false
    t.datetime "deadline", null: false
    t.datetime "email_last_sent", default: -> { "CURRENT_TIMESTAMP" }, null: false
  end

  create_table "player_remember_keys", id: :uuid, default: nil, force: :cascade do |t|
    t.string "key", null: false
    t.datetime "deadline", null: false
  end

  create_table "players", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "name", null: false
    t.boolean "organiser", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "email", limit: 254, null: false
    t.integer "account_status", default: 2, null: false
    t.index ["email"], name: "players_email_unique", unique: true
    t.check_constraint "account_status = ANY (ARRAY[1, 2])", name: "players_account_status_allowed"
    t.check_constraint "email::text = lower(btrim(email::text))", name: "players_email_canonical"
  end

  add_foreign_key "availabilities", "players"
  add_foreign_key "boxes", "leagues"
  add_foreign_key "matches", "boxes"
  add_foreign_key "matches", "players", column: "player_one_id"
  add_foreign_key "matches", "players", column: "player_two_id"
  add_foreign_key "matches", "players", column: "score_entered_by_id"
  add_foreign_key "memberships", "boxes"
  add_foreign_key "memberships", "players"
  add_foreign_key "player_lockouts", "players", column: "id", name: "player_lockouts_players_fk", on_delete: :cascade
  add_foreign_key "player_login_failures", "players", column: "id", name: "player_login_failures_players_fk", on_delete: :cascade
  add_foreign_key "player_password_hashes", "players", column: "id", name: "player_password_hashes_players_fk", on_delete: :cascade
  add_foreign_key "player_password_reset_keys", "players", column: "id", name: "player_password_reset_keys_players_fk", on_delete: :cascade
  add_foreign_key "player_remember_keys", "players", column: "id", name: "player_remember_keys_players_fk", on_delete: :cascade
end
