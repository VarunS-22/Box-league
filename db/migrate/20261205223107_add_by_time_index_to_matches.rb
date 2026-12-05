class AddByTimeIndexToMatches < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  # Backs Match.by_time: scheduled_at ascending with nulls last, then id.
  def change
    add_index :matches, [:scheduled_at, :id], order: {scheduled_at: "ASC NULLS LAST"},
      name: "index_matches_on_scheduled_at_nulls_last_and_id", algorithm: :concurrently
  end
end
