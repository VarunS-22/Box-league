require "rails_helper"

# == Schema Information
#
# Table name: leagues
#
#  id           :uuid             not null, primary key
#  ends_on      :date             not null
#  match_format :string           default("best_of_5"), not null
#  name         :string           not null
#  starts_on    :date             not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
# Indexes
#
#  index_leagues_on_starts_on_and_id  (starts_on,id)
#
RSpec.describe League, type: :model do
  subject { build(:league) }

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

  it "requires starts_on" do
    is_expected.to validate_presence_of(:starts_on)
  end

  it "requires ends_on" do
    is_expected.to validate_presence_of(:ends_on)
  end

  it "requires match_format" do
    is_expected.to validate_presence_of(:match_format)
  end

  it "requires ends_on to be on or after starts_on" do
    record = build(:league, starts_on: Date.new(2000, 1, 2, Date::GREGORIAN), ends_on: Date.new(2000, 1, 1, Date::GREGORIAN))
    record.validate

    expect(record.errors.where(:ends_on, :greater_than_or_equal_to)).not_to be_empty

    record.ends_on = Date.new(2000, 1, 2, Date::GREGORIAN)
    record.validate

    expect(record.errors.where(:ends_on, :greater_than_or_equal_to)).to be_empty
  end

  it "deletes Box records linked by league" do
    record = create(:league)
    referencing_record = create(:box, league: record)

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(Box.exists?(referencing_record.id)).to be(false)
  end
end
