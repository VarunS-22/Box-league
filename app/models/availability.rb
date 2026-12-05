class Availability < ApplicationRecord
  attr_readonly :player_id
  belongs_to :player

  scope :soonest_first, -> { order(starts_at: :asc, id: :asc) }

  validates :starts_at, presence: true
  validates :ends_at, presence: true
  validates :ends_at, comparison: {greater_than: :starts_at}, allow_nil: true, if: :starts_at?
end
