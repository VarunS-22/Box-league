require "rails_helper"

RSpec.describe MatchMaker do
  let(:now) { Time.zone.local(2026, 12, 5, 12) }
  let(:league) { create(:league, starts_on: Date.new(2026, 11, 1), ends_on: Date.new(2026, 12, 31)) }
  let(:box) { create(:box, league:) }
  let(:demo) { join(create(:player, name: "Demo")) }
  let(:alex) { join(create(:player, name: "Alex")) }

  def join(player, into: box)
    create(:membership, box: into, player:)
    player
  end

  def free(player, from, till)
    create(:availability, player:, starts_at: Time.zone.parse("2026-12-#{from}"), ends_at: Time.zone.parse("2026-12-#{till}"))
  end

  def make = described_class.new(box, now:).call

  it "books a match at the start of a 45-minute overlap" do
    free(demo, "07 18:00", "07 20:00")
    free(alex, "07 18:30", "07 21:00")

    expect { make }.to change(Match, :count).by(1)
    match = Match.last
    expect([match.player_one, match.player_two]).to contain_exactly(demo, alex)
    expect(match.scheduled_at).to eq(Time.zone.parse("2026-12-07 18:30"))
    expect(match).to be_scheduled
    expect(match.box).to eq(box)
  end

  it "does not book an overlap shorter than 45 minutes" do
    free(demo, "08 18:00", "08 18:30")
    free(alex, "08 18:00", "08 19:00")

    expect { make }.not_to change(Match, :count)
  end

  it "never pairs players in different boxes" do
    other_box = create(:box, league:)
    jordan = join(create(:player), into: other_box)
    free(demo, "07 18:00", "07 20:00")
    free(jordan, "07 18:00", "07 20:00")

    expect { make }.not_to change(Match, :count)
  end

  it "does not pair players who already have a match this league, unless it was cancelled" do
    free(demo, "07 18:00", "07 20:00")
    free(alex, "07 18:00", "07 20:00")
    existing = create(:match, box:, player_one: demo, player_two: alex, scheduled_at: nil)

    expect { make }.not_to change(Match, :count)

    existing.cancel!
    expect { make }.to change(Match, :count).by(1)
  end

  it "does not book a player into two matches at once" do
    priya = join(create(:player, name: "Priya"))
    free(demo, "07 18:00", "07 19:30")
    free(alex, "07 18:00", "07 19:30")
    free(priya, "07 18:00", "07 19:30")

    created = make

    times = created.map(&:scheduled_at)
    expect(created.size).to eq(2)
    expect(times).to contain_exactly(Time.zone.parse("2026-12-07 18:00"), Time.zone.parse("2026-12-07 18:45"))
    expect(created.map { |match| [match.player_one, match.player_two] }.flatten.tally.values.max).to eq(2)
  end

  it "ignores free times already over and rounds a time already under way up to the quarter hour" do
    free(demo, "05 08:00", "05 10:00")
    free(alex, "05 08:00", "05 10:00")
    free(demo, "05 11:50", "05 14:00")
    free(alex, "05 11:00", "05 14:00")

    make

    expect(Match.last.scheduled_at).to eq(Time.zone.parse("2026-12-05 12:00"))
  end

  it "does nothing for a league that has ended" do
    league.update!(starts_on: Date.new(2026, 9, 1), ends_on: Date.new(2026, 10, 31))
    free(demo, "07 18:00", "07 20:00")
    free(alex, "07 18:00", "07 20:00")

    expect { make }.not_to change(Match, :count)
  end
end
