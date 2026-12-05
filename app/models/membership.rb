class Membership < ApplicationRecord
  attr_readonly :box_id, :player_id
  belongs_to :box
  belongs_to :player

  validates :player, uniqueness: {scope: :box_id}
end
