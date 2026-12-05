class AddForeignKeys < ActiveRecord::Migration[8.1]
  def change
    add_foreign_key "boxes", "leagues", column: "league_id"
    add_foreign_key "memberships", "boxes", column: "box_id"
    add_foreign_key "memberships", "players", column: "player_id"
    add_foreign_key "availabilities", "players", column: "player_id"
    add_foreign_key "matches", "boxes", column: "box_id"
    add_foreign_key "matches", "players", column: "player_one_id"
    add_foreign_key "matches", "players", column: "player_two_id"
    add_foreign_key "matches", "players", column: "score_entered_by_id"
  end
end
