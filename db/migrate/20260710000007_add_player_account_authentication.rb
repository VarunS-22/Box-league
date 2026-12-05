class AddPlayerAccountAuthentication < ActiveRecord::Migration[8.1]
  def change
    add_column "players", "email", :string, limit: 254, null: false
    add_column "players", "account_status", :integer, null: false, default: 2

    add_check_constraint "players", "email = LOWER(BTRIM(email))",
      name: "players_email_canonical"
    add_check_constraint "players", "account_status IN (1, 2)",
      name: "players_account_status_allowed"
    add_index "players", "email", unique: true,
      name: "players_email_unique"

    create_table "player_password_hashes", id: false do |t|
      t.uuid :id, null: false, primary_key: true
      t.string :password_hash, null: false
      t.foreign_key "players", column: :id, on_delete: :cascade,
        name: "player_password_hashes_players_fk"
    end

    create_table "player_password_reset_keys", id: false do |t|
      t.uuid :id, null: false, primary_key: true
      t.string :key, null: false
      t.datetime :deadline, null: false
      t.datetime :email_last_sent, null: false, default: -> { "CURRENT_TIMESTAMP" }
      t.foreign_key "players", column: :id, on_delete: :cascade,
        name: "player_password_reset_keys_players_fk"
    end

    create_table "player_login_failures", id: false do |t|
      t.uuid :id, null: false, primary_key: true
      t.integer :number, null: false, default: 1
      t.foreign_key "players", column: :id, on_delete: :cascade,
        name: "player_login_failures_players_fk"
    end

    create_table "player_lockouts", id: false do |t|
      t.uuid :id, null: false, primary_key: true
      t.string :key, null: false
      t.datetime :deadline, null: false
      t.datetime :email_last_sent
      t.foreign_key "players", column: :id, on_delete: :cascade,
        name: "player_lockouts_players_fk"
    end

    create_table "player_remember_keys", id: false do |t|
      t.uuid :id, null: false, primary_key: true
      t.string :key, null: false
      t.datetime :deadline, null: false
      t.foreign_key "players", column: :id, on_delete: :cascade,
        name: "player_remember_keys_players_fk"
    end
  end
end
