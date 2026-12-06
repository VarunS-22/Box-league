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

  describe "#free_times_of" do
    def free_times(player, booker: nil) = described_class.new(box, now:).free_times_of(player, booker:)

    it "offers quarter-hour start times that leave a whole match inside the opponent's free time" do
      free(alex, "09 18:00", "09 19:30")

      free_time = free_times(alex, booker: demo).sole

      expect(free_time.start_times.map { |time| time.strftime("%H:%M") }).to eq(%w[18:00 18:15 18:30 18:45])
    end

    it "leaves out start times when either player already has a match" do
      free(alex, "09 18:00", "09 20:00")
      create(:match, box:, player_one: demo, player_two: join(create(:player)), scheduled_at: Time.zone.parse("2026-12-09 18:30"))

      starts = free_times(alex, booker: demo).sole.start_times.map { |time| time.strftime("%H:%M") }

      expect(starts).to eq(%w[19:15])
    end

    it "marks when the booker is free too and starts there by default" do
      free(alex, "09 18:00", "09 20:00")
      free(demo, "09 18:45", "09 21:00")

      free_time = free_times(alex, booker: demo).sole

      expect(free_time.both_free).to eq([[Time.zone.parse("2026-12-09 18:45"), Time.zone.parse("2026-12-09 20:00")]])
      expect(free_time.default_start).to eq(Time.zone.parse("2026-12-09 18:45"))
    end

    it "lists free times without start times when nobody is booking, and leaves out free times already over" do
      free(alex, "04 18:00", "04 20:00")
      free(alex, "09 18:00", "09 20:00")

      free_time = free_times(alex).sole

      expect(free_time.availability.starts_at).to eq(Time.zone.parse("2026-12-09 18:00"))
      expect(free_time.start_times).to be_empty
    end
  end

  describe "#book" do
    def book(starts_at, player: demo, opponent: alex)
      described_class.new(box, now:).book(player, opponent, starts_at && Time.zone.parse(starts_at))
    end

    before { free(alex, "09 18:00", "09 20:00") }

    it "books the match at a start time inside the opponent's free time, even when the booker added no free time" do
      booking = nil
      expect { booking = book("2026-12-09 19:15") }.to change(Match, :count).by(1)

      expect(booking.problem).to be_nil
      expect(booking.match).to have_attributes(box:, player_one: demo, player_two: alex,
        scheduled_at: Time.zone.parse("2026-12-09 19:15"), status: "scheduled")
    end

    it "refuses a time that would run past the end of the opponent's free time" do
      expect(book("2026-12-09 19:30").problem).to eq(:not_free)
      expect(book("2026-12-09 17:45").problem).to eq(:not_free)
    end

    it "refuses when either player already has a match then, in any box" do
      other_box = create(:box, league: create(:league, starts_on: Date.new(2026, 11, 1), ends_on: Date.new(2026, 12, 31)))
      create(:match, box: other_box, player_one: join(alex, into: other_box), player_two: join(create(:player), into: other_box),
        scheduled_at: Time.zone.parse("2026-12-09 18:30"))

      expect(book("2026-12-09 18:00").problem).to eq(:clash)
      expect(book("2026-12-09 19:15").problem).to be_nil
    end

    it "refuses a pair that already has a match, unless it was cancelled" do
      match = create(:match, box:, player_one: alex, player_two: demo, scheduled_at: nil)
      expect(book("2026-12-09 18:00").problem).to eq(:already_matched)

      match.cancel!
      expect(book("2026-12-09 18:00").problem).to be_nil
    end

    it "refuses players outside the box, the same player twice, missing and past times, and a finished league" do
      expect(book("2026-12-09 18:00", player: create(:player)).problem).to eq(:not_in_box)
      expect(book("2026-12-09 18:00", opponent: demo).problem).to eq(:same_player)
      expect(book(nil).problem).to eq(:no_time)
      expect(book("2026-12-05 11:00").problem).to eq(:past)

      league.update!(ends_on: Date.new(2026, 12, 8))
      expect(book("2026-12-09 18:00").problem).to eq(:outside_league)
      league.update!(ends_on: Date.new(2026, 12, 4))
      expect(book("2026-12-09 18:00").problem).to eq(:league_over)
      expect(Match.count).to eq(0)
    end
  end
end
