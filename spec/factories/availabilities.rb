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
FactoryBot.define do
  factory :availability, class: "Availability" do
    starts_at { Time.utc(2000, 1, 1) }
    ends_at { Time.utc(2000, 1, 2) }
    association :player, factory: :player
  end
end
