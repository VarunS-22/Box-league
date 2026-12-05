require "rails_helper"

# == Schema Information
#
# Table name: boxes
#
#  id         :uuid             not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  league_id  :uuid             not null
#
# Indexes
#
#  index_boxes_on_league_id_and_name  (league_id,name) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (league_id => leagues.id)
#
RSpec.describe Box, type: :model do
  subject { build(:box) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires name" do
    is_expected.to validate_presence_of(:name)
  end

  it "normalizes name" do
    is_expected.to normalize(:name).from(" \tMiXeD \n Text \t ").to("MiXeD Text")
  end

  it "normalizes blank name to nil" do
    is_expected.to normalize(:name).from(" \t \n").to(nil)
  end

  it "requires league" do
    record = build(:box, league: nil)
    record.validate

    expect(record.errors[:league]).not_to be_empty
  end

  it "requires league and name to be unique" do
    existing = create(:box)

    expect(existing).to validate_uniqueness_of(:name).scoped_to(:league_id)
  end

  it "deletes Membership records linked by box" do
    record = create(:box)
    referencing_record = create(:membership, box: record)
    retained_player = referencing_record.player

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(Membership.exists?(referencing_record.id)).to be(false)
    expect(Player.exists?(retained_player.id)).to be(true)
  end

  it "deletes Match records linked by box" do
    record = create(:box)
    referencing_record = create(:match, box: record)
    retained_player_one = referencing_record.player_one
    retained_player_two = referencing_record.player_two

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(Match.exists?(referencing_record.id)).to be(false)
    expect(Player.exists?(retained_player_one.id)).to be(true)
    expect(Player.exists?(retained_player_two.id)).to be(true)
  end
end
