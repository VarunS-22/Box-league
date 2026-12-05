class CreatePlayers < ActiveRecord::Migration[8.1]
  def change
    create_table "players", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string "name", null: false
      t.boolean "organiser", default: false, null: false
      t.timestamps null: false
    end
  end
end
