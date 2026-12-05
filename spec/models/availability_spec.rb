require "rails_helper"

RSpec.describe Availability, type: :model do
  subject { build(:availability) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires starts_at" do
    is_expected.to validate_presence_of(:starts_at)
  end

  it "requires ends_at" do
    is_expected.to validate_presence_of(:ends_at)
  end

  it "requires player" do
    record = build(:availability, player: nil)
    record.validate

    expect(record.errors[:player]).not_to be_empty
  end

  it "requires ends_at to be after starts_at" do
    record = build(:availability, starts_at: Time.utc(2000, 1, 2), ends_at: Time.utc(2000, 1, 2))
    record.validate

    expect(record.errors.where(:ends_at, :greater_than)).not_to be_empty

    record.ends_at = Time.utc(2000, 1, 3)
    record.validate

    expect(record.errors.where(:ends_at, :greater_than)).to be_empty
  end
end
