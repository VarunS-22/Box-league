class CreateMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table "memberships", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.uuid "box_id", null: false
      t.uuid "player_id", null: false
      t.timestamps null: false
      t.index ["player_id"], name: "index_memberships_on_player_id"
      t.index ["box_id", "player_id"], name: "index_memberships_on_box_id_and_player_id", unique: true
    end
  end
end
