class CreateMatches < ActiveRecord::Migration[8.1]
  def change
    create_table "matches", id: :uuid, default: -> { "uuidv7()" } do |t|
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
      t.timestamps null: false
      t.index ["box_id"], name: "index_matches_on_box_id"
      t.index ["player_one_id"], name: "index_matches_on_player_one_id"
      t.index ["player_two_id"], name: "index_matches_on_player_two_id"
      t.index ["score_entered_by_id"], name: "index_matches_on_score_entered_by_id"
    end
  end
end
