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

  def awaiting_match(entered_by_side: :one)
    match = create(:match, :with_finished_score)
    match.submit_score!((entered_by_side == :one) ? match.player_one : match.player_two)
    match
  end

  it "allows confirm_score only for the opponent of whoever entered the score" do
    match = awaiting_match
    outsider = create(:player)

    expect(described_class.new(match, user: match.player_two).apply(:confirm_score?)).to be_truthy
    expect(described_class.new(match, user: match.player_one).apply(:confirm_score?)).to be_falsey
    expect(described_class.new(match, user: outsider).apply(:confirm_score?)).to be_falsey
    expect(described_class.new(match, user: nil).apply(:confirm_score?)).to be_falsey
  end

  it "shows in the confirm_score scope only matches the account may confirm" do
    mine_to_confirm = awaiting_match
    opponent = mine_to_confirm.player_two
    entered_by_me = create(:match, :with_finished_score, box: mine_to_confirm.box, player_one: opponent, player_two: create(:player))
    entered_by_me.submit_score!(opponent)
    unscored = create(:match)

    scope = described_class.new(user: opponent).apply_scope(Match.all, type: :active_record_relation, name: :confirm_score)
    expect(scope).to contain_exactly(mine_to_confirm)
    [opponent, mine_to_confirm.player_one, unscored.player_one].each do |account|
      allowed = Match.all.select { |match| described_class.new(match, user: account).apply(:confirm_score?) }
      expect(described_class.new(user: account).apply_scope(Match.all, type: :active_record_relation, name: :confirm_score))
        .to match_array(allowed)
    end
  end
end
