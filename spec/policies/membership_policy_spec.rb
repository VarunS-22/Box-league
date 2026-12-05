require "rails_helper"
require "action_policy/rspec"

RSpec.describe MembershipPolicy do
  it "allows manage only for the authorized account" do
    user = create(:player)
    other_user = create(:player)
    record = create(:membership, player: user)

    expect(described_class.new(record, user: user).apply(:manage?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:manage?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:manage?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:manage?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:manage?)).to be_falsey
    expect(described_class.new(build(:membership, player: nil), user: user).apply(:manage?)).to be_falsey
  end

  it "allows manage on exactly the records in the manage scope" do
    user = create(:player)
    other_user = create(:player)
    allowed_membership = create(:membership, player: user)
    other_membership = create(:membership, player: other_user)

    allowed_records = lambda do |account|
      Membership.all.select { |membership| described_class.new(membership, user: account).apply(:manage?) }
    end

    expect(allowed_records.call(user)).to include(allowed_membership)
    expect(allowed_records.call(user)).not_to include(other_membership)
    [user, other_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(Membership.all, type: :active_record_relation, name: :manage)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end

  it "uses manage permissions for destroy" do
    policy = described_class.new(user: nil)
    expect(:destroy?).to be_an_alias_of(policy, :manage?)
  end
end
