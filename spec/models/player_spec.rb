require "rails_helper"

# == Schema Information
#
# Table name: players
#
#  id             :uuid             not null, primary key
#  account_status :integer          default(2), not null
#  email          :string(254)      not null
#  name           :string           not null
#  organiser      :boolean          default(FALSE), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
# Indexes
#
#  players_email_unique  (email) UNIQUE
#
RSpec.describe Player, type: :model do
  subject { build(:player) }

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

  it "requires organiser" do
    is_expected.not_to allow_value(nil).for(:organiser)
  end

  it "accepts false for organiser" do
    is_expected.to allow_value(false).for(:organiser)
  end

  it "deletes Membership records linked by player" do
    record = create(:player)
    referencing_record = create(:membership, player: record)
    retained_box = referencing_record.box

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(Membership.exists?(referencing_record.id)).to be(false)
    expect(Box.exists?(retained_box.id)).to be(true)
  end

  it "deletes Availability records linked by player" do
    record = create(:player)
    referencing_record = create(:availability, player: record)

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(Availability.exists?(referencing_record.id)).to be(false)
  end

  it "prevents deletion while Match.player_one references the record" do
    record = create(:player)
    referencing_record = create(:match, player_one: record)

    expect {
      described_class.transaction(requires_new: true) { record.destroy! }
    }.to raise_error(ActiveRecord::InvalidForeignKey)

    expect(described_class.exists?(record.id)).to be(true)
    expect(referencing_record.reload.player_one_id).to eq(record.id)
  end

  it "prevents deletion while Match.player_two references the record" do
    record = create(:player)
    referencing_record = create(:match, player_two: record)

    expect {
      described_class.transaction(requires_new: true) { record.destroy! }
    }.to raise_error(ActiveRecord::InvalidForeignKey)

    expect(described_class.exists?(record.id)).to be(true)
    expect(referencing_record.reload.player_two_id).to eq(record.id)
  end

  it "clears Match.score_entered_by while retaining the record" do
    record = create(:player)
    referencing_record = create(:match, score_entered_by: record)

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(referencing_record.reload.score_entered_by_id).to be_nil
  end
end
