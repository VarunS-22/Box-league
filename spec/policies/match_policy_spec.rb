require "rails_helper"

RSpec.describe MatchPolicy do
  it "allows update only for the authorized account" do
    user = create(:player)
    other_user = create(:player)
    record = create(:match, player_one: user)

    expect(described_class.new(record, user: user).apply(:update?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:update?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:update?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:update?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:update?)).to be_falsey
  end

  it "allows update on exactly the records in the update scope" do
    user = create(:player)
    other_user = create(:player)
    allowed_match = create(:match, player_one: user)
    other_match = create(:match, player_one: other_user)

    allowed_records = lambda do |account|
      Match.all.select { |match| described_class.new(match, user: account).apply(:update?) }
    end

    expect(allowed_records.call(user)).to include(allowed_match)
    expect(allowed_records.call(user)).not_to include(other_match)
    [user, other_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(Match.all, type: :active_record_relation, name: :update)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end

  it "denies confirm_score without a persisted account" do
    user = Player.new
    record = Match.new

    expect(described_class.new(record, user: nil).apply(:confirm_score?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:confirm_score?)).to be_falsey
    expect(described_class.new(record, user: user).apply(:confirm_score?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:confirm_score?)).to be_falsey
  end
end
