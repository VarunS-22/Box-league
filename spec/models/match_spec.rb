require "rails_helper"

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

  it "enforces match.squash_score" do
    raise NotImplementedError,
      "match.squash_score is not written yet. Its owner description says what it enforces: Every game entered is a finished squash game: the winner has at least 11 points and wins by 2 or more, and a game that goes past 11 ends exactly 2 apart (11\u20139, 12\u201310 and 14\u201312 are valid; 11\u201310, 10\u20138 and 14\u201310 are not). Games are entered in order with no gaps, and no game is entered after one player has already won the match: 2 games in a League set to Best of 3 games, 3 games in Best of 5 games. Replace this example with one that builds a record the rule rejects and expects its error."
  end

  it "orders records as match.by_time describes" do
    raise NotImplementedError,
      "match.by_time is not written yet. Replace this example with one whose records the scope returns ordered by scheduled_at ascending with nulls last, then id ascending."
  end
end
