require "rails_helper"
require "action_policy/rspec"

RSpec.describe AvailabilityPolicy do
  it "allows manage only for the authorized account" do
    user = create(:player)
    other_user = create(:player)
    record = create(:availability, player: user)

    expect(described_class.new(record, user: user).apply(:manage?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:manage?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:manage?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:manage?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:manage?)).to be_falsey
    expect(described_class.new(build(:availability, player: nil), user: user).apply(:manage?)).to be_falsey
  end

  it "allows manage on exactly the records in the manage scope" do
    user = create(:player)
    other_user = create(:player)
    allowed_availability = create(:availability, player: user)
    other_availability = create(:availability, player: other_user)

    allowed_records = lambda do |account|
      Availability.all.select { |availability| described_class.new(availability, user: account).apply(:manage?) }
    end

    expect(allowed_records.call(user)).to include(allowed_availability)
    expect(allowed_records.call(user)).not_to include(other_availability)
    [user, other_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(Availability.all, type: :active_record_relation, name: :manage)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end

  it "allows read only for the authorized account" do
    user = create(:player)
    other_user = create(:player)
    record = create(:availability, player: user)

    expect(described_class.new(record, user: user).apply(:read?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:read?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:read?)).to be_falsey
    expect(described_class.new(build(:availability, player: nil), user: user).apply(:read?)).to be_falsey
  end

  it "allows read on exactly the records in the read scope" do
    user = create(:player)
    other_user = create(:player)
    allowed_availability = create(:availability, player: user)
    other_availability = create(:availability, player: other_user)

    allowed_records = lambda do |account|
      Availability.all.select { |availability| described_class.new(availability, user: account).apply(:read?) }
    end

    expect(allowed_records.call(user)).to include(allowed_availability)
    expect(allowed_records.call(user)).not_to include(other_availability)
    [user, other_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(Availability.all, type: :active_record_relation, name: :read)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end

  it "uses manage permissions for destroy" do
    policy = described_class.new(user: nil)
    expect(:destroy?).to be_an_alias_of(policy, :manage?)
  end
end
