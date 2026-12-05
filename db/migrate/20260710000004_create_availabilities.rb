class CreateAvailabilities < ActiveRecord::Migration[8.1]
  def change
    create_table "availabilities", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.datetime "starts_at", null: false
      t.datetime "ends_at", null: false
      t.uuid "player_id", null: false
      t.timestamps null: false
      t.index ["player_id"], name: "index_availabilities_on_player_id"
      t.index ["starts_at", "id"], name: "index_availabilities_on_starts_at_and_id"
    end
  end
end
