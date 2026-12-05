require "rails_helper"

RSpec.describe Standings do
  let(:box) { create(:box) }
  let!(:demo) { join("Demo") }
  let!(:alex) { join("Alex") }
  let!(:priya) { join("Priya") }
  let!(:sam) { join("Sam") }

  def join(name)
    player = create(:player, name:)
    create(:membership, box:, player:)
    player
  end

  def played(one, two, *games, confirm: true)
    match = create(:match, box:, player_one: one, player_two: two)
    games.each_with_index do |(a, b), index|
      match.public_send(:"game_#{index + 1}_player_one=", a)
      match.public_send(:"game_#{index + 1}_player_two=", b)
    end
    match.save!
    match.submit_score!(one)
    match.confirm_score! if confirm
    match
  end

  def row(standings, player) = standings.rows.find { |r| r.player == player }

  it "gives 3 points for a win and 1 for a loss, then orders by game difference" do
    played(demo, sam, [11, 7], [9, 11], [12, 10], [11, 8])
    played(alex, priya, [11, 4], [11, 8], [11, 6])

    standings = described_class.new(box)

    expect(standings.rows.map(&:player)).to eq([alex, demo, sam, priya])
    expect(row(standings, alex)).to have_attributes(place: 1, played: 1, won: 1, lost: 0, games_won: 3, games_lost: 0, points: 3, game_difference: 3)
    expect(row(standings, demo)).to have_attributes(place: 2, points: 3, game_difference: 2)
    expect(row(standings, sam)).to have_attributes(place: 3, points: 1, game_difference: -2)
    expect(row(standings, priya)).to have_attributes(place: 4, points: 1, game_difference: -3)
    expect(standings.matches_played).to eq(2)
    expect(standings.matches_total).to eq(6)
  end

  it "counts only confirmed matches" do
    played(demo, priya, [8, 11], [11, 13], [11, 9], [6, 11], confirm: false)

    standings = described_class.new(box)

    expect(row(standings, demo)).to have_attributes(played: 0, points: 0)
    expect(standings.matches_played).to eq(0)
  end

  it "lets players level on points and game difference share a place" do
    played(demo, sam, [11, 7], [11, 7], [11, 7])
    played(alex, priya, [11, 7], [11, 7], [11, 7])

    places = described_class.new(box).rows.to_h { |r| [r.player, r.place] }

    expect(places.values_at(alex, demo)).to eq([1, 1])
    expect(places.values_at(priya, sam)).to eq([3, 3])
  end
end
