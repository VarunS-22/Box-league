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

  describe "box player pages" do
    let(:league) { create(:league, starts_on: Date.current - 10, ends_on: Date.current + 30) }
    let(:box) { create(:box, league:) }
    let(:other_box) { create(:box, league:) }
    let(:player) { create(:player) }
    let(:boxmate) { create(:player) }
    let(:outsider) { create(:player) }
    let(:organiser) { create(:player, organiser: true) }
    let!(:membership) { create(:membership, box:, player:) }
    let!(:boxmate_membership) { create(:membership, box:, player: boxmate) }
    let!(:outsider_membership) { create(:membership, box: other_box, player: outsider) }

    def allowed?(rule, record, account) = described_class.new(record, user: account).apply(rule)

    it "lets players in the same box and organisers see a box player's free times and matches" do
      expect(allowed?(:view_schedule?, membership, boxmate)).to be(true)
      expect(allowed?(:view_schedule?, membership, player)).to be(true)
      expect(allowed?(:view_schedule?, membership, organiser)).to be(true)
      expect(allowed?(:view_schedule?, membership, outsider)).to be(false)
      expect(allowed?(:view_schedule?, membership, nil)).to be_falsey
      expect(allowed?(:view_schedule?, nil, boxmate)).to be_falsey
    end

    it "allows view_schedule on exactly the records in the view_schedule scope" do
      [player, boxmate, outsider, organiser, nil].each do |account|
        allowed = Membership.all.select { |record| allowed?(:view_schedule?, record, account) }
        scope = described_class.new(user: account).apply_scope(Membership.all, type: :active_record_relation, name: :view_schedule)
        expect(scope).to match_array(allowed)
      end
    end

    it "lets only another player in the same box book, while the league runs" do
      expect(allowed?(:book?, membership, boxmate)).to be(true)
      expect(allowed?(:book?, membership, player)).to be(false)
      expect(allowed?(:book?, membership, outsider)).to be(false)
      expect(allowed?(:book?, membership, organiser)).to be(false)
      expect(allowed?(:book?, membership, nil)).to be_falsey

      league.update!(starts_on: Date.current - 60, ends_on: Date.current - 1)
      expect(allowed?(:book?, membership.reload, boxmate)).to be(false)
    end
  end
end
