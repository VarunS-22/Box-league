# == Schema Information
#
# Table name: availabilities
#
#  id         :uuid             not null, primary key
#  ends_at    :datetime         not null
#  starts_at  :datetime         not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  player_id  :uuid             not null
#
# Indexes
#
#  index_availabilities_on_player_id         (player_id)
#  index_availabilities_on_starts_at_and_id  (starts_at,id)
#
# Foreign Keys
#
#  fk_rails_...  (player_id => players.id)
#
class Availability < ApplicationRecord
  attr_readonly :player_id
  belongs_to :player

  scope :soonest_first, -> { order(starts_at: :asc, id: :asc) }

  validates :starts_at, presence: true
  validates :ends_at, presence: true
  validates :ends_at, comparison: {greater_than: :starts_at}, allow_nil: true, if: :starts_at?
end
