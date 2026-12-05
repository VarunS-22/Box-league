require "rails_helper"

# == Schema Information
#
# Table name: matches
#
#  id                  :uuid             not null, primary key
#  game_1_player_one   :integer
#  game_1_player_two   :integer
#  game_2_player_one   :integer
#  game_2_player_two   :integer
#  game_3_player_one   :integer
#  game_3_player_two   :integer
#  game_4_player_one   :integer
#  game_4_player_two   :integer
#  game_5_player_one   :integer
#  game_5_player_two   :integer
#  scheduled_at        :datetime
#  score_confirmed_at  :datetime
#  score_entered_at    :datetime
#  status              :string           not null
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  box_id              :uuid             not null
#  player_one_id       :uuid             not null
#  player_two_id       :uuid             not null
#  score_entered_by_id :uuid
#
# Indexes
#
#  index_matches_on_box_id                          (box_id)
#  index_matches_on_player_one_id                   (player_one_id)
#  index_matches_on_player_two_id                   (player_two_id)
#  index_matches_on_scheduled_at_nulls_last_and_id  (scheduled_at,id)
#  index_matches_on_score_entered_by_id             (score_entered_by_id)
#
# Foreign Keys
#
#  fk_rails_...  (box_id => boxes.id)
#  fk_rails_...  (player_one_id => players.id)
#  fk_rails_...  (player_two_id => players.id)
#  fk_rails_...  (score_entered_by_id => players.id)
#
RSpec.describe Match, type: :model do
  subject { build(:match) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "allows scheduled_at to be absent" do
    is_expected.to allow_value(nil).for(:scheduled_at)
  end

  it "allows score_entered_at to be absent" do
    is_expected.to allow_value(nil).for(:score_entered_at)
  end

  it "allows score_confirmed_at to be absent" do
    is_expected.to allow_value(nil).for(:score_confirmed_at)
  end

  it "allows game_1_player_one to be absent" do
    is_expected.to allow_value(nil).for(:game_1_player_one)
  end

  it "allows game_1_player_two to be absent" do
    is_expected.to allow_value(nil).for(:game_1_player_two)
  end

  it "allows game_2_player_one to be absent" do
    is_expected.to allow_value(nil).for(:game_2_player_one)
  end

  it "allows game_2_player_two to be absent" do
    is_expected.to allow_value(nil).for(:game_2_player_two)
  end

  it "allows game_3_player_one to be absent" do
    is_expected.to allow_value(nil).for(:game_3_player_one)
  end

  it "allows game_3_player_two to be absent" do
    is_expected.to allow_value(nil).for(:game_3_player_two)
  end

  it "allows game_4_player_one to be absent" do
    is_expected.to allow_value(nil).for(:game_4_player_one)
  end

  it "allows game_4_player_two to be absent" do
    is_expected.to allow_value(nil).for(:game_4_player_two)
  end

  it "allows game_5_player_one to be absent" do
    is_expected.to allow_value(nil).for(:game_5_player_one)
  end

  it "allows game_5_player_two to be absent" do
    is_expected.to allow_value(nil).for(:game_5_player_two)
  end

  it "validates game_1_player_one as an integer" do
    is_expected.to validate_numericality_of(:game_1_player_one).only_integer.is_greater_than_or_equal_to(0)
  end

  it "validates game_1_player_two as an integer" do
    is_expected.to validate_numericality_of(:game_1_player_two).only_integer.is_greater_than_or_equal_to(0)
  end

  it "validates game_2_player_one as an integer" do
    is_expected.to validate_numericality_of(:game_2_player_one).only_integer.is_greater_than_or_equal_to(0)
  end

  it "validates game_2_player_two as an integer" do
    is_expected.to validate_numericality_of(:game_2_player_two).only_integer.is_greater_than_or_equal_to(0)
  end

  it "validates game_3_player_one as an integer" do
    is_expected.to validate_numericality_of(:game_3_player_one).only_integer.is_greater_than_or_equal_to(0)
  end

  it "validates game_3_player_two as an integer" do
    is_expected.to validate_numericality_of(:game_3_player_two).only_integer.is_greater_than_or_equal_to(0)
  end

  it "validates game_4_player_one as an integer" do
    is_expected.to validate_numericality_of(:game_4_player_one).only_integer.is_greater_than_or_equal_to(0)
  end

  it "validates game_4_player_two as an integer" do
    is_expected.to validate_numericality_of(:game_4_player_two).only_integer.is_greater_than_or_equal_to(0)
  end

  it "validates game_5_player_one as an integer" do
    is_expected.to validate_numericality_of(:game_5_player_one).only_integer.is_greater_than_or_equal_to(0)
  end

  it "validates game_5_player_two as an integer" do
    is_expected.to validate_numericality_of(:game_5_player_two).only_integer.is_greater_than_or_equal_to(0)
  end

  it "requires box" do
    record = build(:match, box: nil)
    record.validate

    expect(record.errors[:box]).not_to be_empty
  end

  it "requires player_one" do
    record = build(:match, player_one: nil)
    record.validate

    expect(record.errors[:player_one]).not_to be_empty
  end

  it "requires player_two" do
    record = build(:match, player_two: nil)
    record.validate

    expect(record.errors[:player_two]).not_to be_empty
  end

  describe "match.squash_score" do
    def scored(*games, format: "best_of_5")
      match = build(:match)
      match.box.league.match_format = format
      games.each_with_index do |(one, two), index|
        match.public_send(:"game_#{index + 1}_player_one=", one)
        match.public_send(:"game_#{index + 1}_player_two=", two)
      end
      match
    end

    it "accepts finished games, including extended ones that end 2 apart" do
      expect(scored([11, 9], [12, 10], [14, 12])).to be_valid
      expect(scored([7, 11], [10, 12], [11, 0])).to be_valid
    end

    it "rejects a game without a 2-point lead" do
      match = scored([11, 10])
      expect(match).not_to be_valid
      expect(match.errors.details[:game_1_player_one]).to include(a_hash_including(error: :squash_score))
    end

    it "rejects a winner below 11" do
      match = scored([10, 8])
      expect(match).not_to be_valid
      expect(match.errors[:game_1_player_one].join).to include("10–8")
    end

    it "rejects a game past 11 that does not end exactly 2 apart" do
      expect(scored([14, 10])).not_to be_valid
    end

    it "rejects a game entered after a blank game" do
      match = scored([11, 5], nil, [11, 7])
      expect(match).not_to be_valid
      expect(match.errors.details[:game_3_player_one]).to include(a_hash_including(error: :squash_score))
    end

    it "rejects a game with only one player's points" do
      expect(scored([11, nil])).not_to be_valid
    end

    it "rejects a game after the match is won: 3 games in best of 5" do
      expect(scored([11, 4], [11, 8], [11, 6])).to be_valid
      match = scored([11, 4], [11, 8], [11, 6], [11, 3])
      expect(match).not_to be_valid
      expect(match.errors.details[:game_4_player_one]).to include(a_hash_including(error: :squash_score))
    end

    it "rejects a game after the match is won: 2 games in best of 3" do
      expect(scored([11, 4], [11, 8], format: "best_of_3")).to be_valid
      expect(scored([11, 4], [11, 8], [11, 6], format: "best_of_3")).not_to be_valid
    end

    it "rejects game 4 or 5 in a best-of-3 match" do
      match = scored([11, 4], [8, 11], [11, 6], [11, 2], format: "best_of_3")
      expect(match).not_to be_valid
    end

    it "lets an unfinished match be saved, but it is not complete" do
      match = scored([11, 7], [11, 9])
      expect(match).to be_valid
      expect(match.score_complete?).to be(false)
      expect(match.squash_score_card.status).to eq([:next_game, 3])
    end

    it "knows the winner of a finished match" do
      match = scored([11, 7], [9, 11], [12, 10], [11, 8])
      expect(match.score_complete?).to be(true)
      expect(match.winner).to eq(match.player_one)
      expect(match.games_won).to eq(one: 3, two: 1)
    end
  end

  it "requires two different players" do
    match = build(:match)
    match.player_two = match.player_one
    match.validate

    expect(match.errors.details[:player_two]).to include(a_hash_including(error: :same_as_player_one))
  end

  it "requires both players to belong to the match's box" do
    match = create(:match)
    outsider = create(:player)
    match.player_two = outsider
    match.validate

    expect(match.errors.details[:player_two]).to include(a_hash_including(error: :not_in_box))
  end

  it "orders records as match.by_time describes" do
    box = create(:box)
    later = create(:match, box:, scheduled_at: Time.zone.local(2026, 12, 8, 18))
    unscheduled = create(:match, box:, scheduled_at: nil)
    earlier = create(:match, box:, scheduled_at: Time.zone.local(2026, 12, 7, 18))
    also_unscheduled = create(:match, box:, scheduled_at: nil)

    expect(described_class.by_time.to_a).to eq([earlier, later, unscheduled, also_unscheduled])
  end

  it "splits matches into upcoming and past" do
    now = Time.zone.local(2026, 12, 5, 12)
    box = create(:box)
    soon = create(:match, box:, scheduled_at: now + 1.hour)
    unscheduled = create(:match, box:, scheduled_at: nil)
    gone_by = create(:match, box:, scheduled_at: now - 1.hour)
    cancelled = create(:match, box:, scheduled_at: now + 2.hours)
    cancelled.cancel!

    expect(described_class.upcoming(now)).to contain_exactly(soon, unscheduled)
    expect(described_class.past(now)).to contain_exactly(gone_by, cancelled)
    expect(gone_by.overdue?(now)).to be(true)
  end
end
