require "rails_helper"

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
RSpec.describe Membership, type: :model do
  subject { build(:membership) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires box" do
    record = build(:membership, box: nil)
    record.validate

    expect(record.errors[:box]).not_to be_empty
  end

  it "requires player" do
    record = build(:membership, player: nil)
    record.validate

    expect(record.errors[:player]).not_to be_empty
  end

  it "requires box and player to be unique" do
    existing = create(:membership)

    expect(existing).to validate_uniqueness_of(:player).scoped_to(:box_id)
  end

  it "lets a player join only one box in a league" do
    league = create(:league)
    first_box = create(:box, league:, name: "Box 1")
    second_box = create(:box, league:, name: "Box 2")
    player = create(:player)
    create(:membership, box: first_box, player:)

    record = build(:membership, box: second_box, player:)
    record.validate

    expect(record.errors.details[:player]).to include(a_hash_including(error: :already_in_league_box))
    expect(build(:membership, box: create(:box), player:)).to be_valid
  end
end
