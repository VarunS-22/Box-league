require "rails_helper"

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
end
