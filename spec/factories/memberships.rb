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
FactoryBot.define do
  factory :membership, class: "Membership" do
    association :box, factory: :box
    association :player, factory: :player
  end
end
