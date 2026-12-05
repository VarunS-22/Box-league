# == Schema Information
#
# Table name: memberships
#
#  id         :uuid             not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  box_id     :uuid             not null
#  player_id  :uuid             not null
#
# Indexes
#
#  index_memberships_on_box_id_and_player_id  (box_id,player_id) UNIQUE
#  index_memberships_on_player_id             (player_id)
#
# Foreign Keys
#
#  fk_rails_...  (box_id => boxes.id)
#  fk_rails_...  (player_id => players.id)
#
class Membership < ApplicationRecord
  attr_readonly :box_id, :player_id
  belongs_to :box
  belongs_to :player

  validates :player, uniqueness: {scope: :box_id}
  validate :one_box_per_league

  private

  # A player may join only one Box in a League.
  def one_box_per_league
    return if box.nil? || player.nil? || box.league_id.nil?
    other = Membership.joins(:box).where(player:, boxes: {league_id: box.league_id})
    other = other.where.not(id:) if persisted?
    return unless other.where.not(box_id: box.id).exists?
    errors.add(:player, :already_in_league_box, message: I18n.t("activerecord.errors.models.membership.already_in_league_box"))
  end
end
