class CreateBoxes < ActiveRecord::Migration[8.1]
  def change
    create_table "boxes", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string "name", null: false
      t.uuid "league_id", null: false
      t.timestamps null: false
      t.index ["league_id", "name"], name: "index_boxes_on_league_id_and_name", unique: true
    end
  end
end
