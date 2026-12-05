class CreateLeagues < ActiveRecord::Migration[8.1]
  def change
    create_table "leagues", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string "name", null: false
      t.date "starts_on", null: false
      t.date "ends_on", null: false
      t.string "match_format", default: "best_of_5", null: false
      t.timestamps null: false
      t.index ["starts_on", "id"], name: "index_leagues_on_starts_on_and_id"
    end
  end
end
