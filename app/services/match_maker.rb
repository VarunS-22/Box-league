# Books matches from free times.
#
# For a Box in a League that has not ended, pairs players in the Box who have no match against each other yet
# (a Cancelled match does not count) when their free times overlap by at least MATCH_LENGTH, and creates a
# Scheduled match at the start of the earliest such overlap. A player is never booked into two matches at once.
# Players book the court themselves.
#
# It runs inside the request whenever free times change, a player joins a box, or a match is cancelled: the
# production job queue is in-process and loses queued work when the service sleeps.
class MatchMaker
  MATCH_LENGTH = 45.minutes
  ROUND_TO = 15.minutes

  def self.for_player(player, now: Time.current)
    Box.joins(:league, :memberships)
      .where(memberships: {player_id: player.id})
      .where(leagues: {ends_on: now.to_date..})
      .flat_map { |box| new(box, now:).call }
  end

  def initialize(box, now: Time.current)
    @box = box
    @now = now
  end

  # Returns the matches it created.
  def call
    return [] if @box.league.ends_on < @now.to_date

    @box.with_lock do
      created = []
      while (pairing = next_pairing)
        player_one, player_two, starts_at = pairing
        created << @box.matches.create!(player_one:, player_two:, scheduled_at: starts_at)
        busy[player_one.id] << starts_at
        busy[player_two.id] << starts_at
        paired << pair_key(player_one, player_two)
      end
      created
    end
  end

  # Times both players of a Scheduled match could play instead, from their free times (for Reschedule).
  # The match's current time stays booked, so every suggestion is a different time.
  def suggestions_for(match, limit: 3)
    slots[match.player_one_id].product(slots[match.player_two_id]).filter_map do |slot_one, slot_two|
      start = round_up([slot_one.starts_at, slot_two.starts_at, @now].max)
      finish = [slot_one.ends_at, slot_two.ends_at].min
      start = after_conflicts(start, match.player_one, match.player_two) while start && conflict?(start, match.player_one, match.player_two)
      next unless start && start + MATCH_LENGTH <= finish && start <= league_end
      Suggestion.new(starts_at: start, free_from: [slot_one.starts_at, slot_two.starts_at].max, free_until: finish)
    end.uniq(&:starts_at).sort_by(&:starts_at).first(limit)
  end

  Suggestion = Struct.new(:starts_at, :free_from, :free_until)

  # One of a box player's free times, for their page. With a booker: the start times at which the booker could play
  # them inside it, and the parts of it the booker is free too.
  FreeTime = Struct.new(:availability, :start_times, :both_free) do
    # The first start time inside a stretch when both players are free, otherwise the first start time.
    def default_start
      start_times.find { |time| both_free.any? { |from, till| time >= from && time + MATCH_LENGTH <= till } } ||
        start_times.first
    end
  end

  def free_times_of(player, booker: nil)
    slots[player.id].map do |slot|
      next FreeTime.new(availability: slot, start_times: [], both_free: []) unless booker

      both_free = slots[booker.id].filter_map do |mine|
        from = [mine.starts_at, slot.starts_at].max
        till = [mine.ends_at, slot.ends_at].min
        [from, till] if till > from
      end
      FreeTime.new(availability: slot, start_times: start_times_in(slot, booker, player), both_free:)
    end
  end

  Booking = Struct.new(:match, :problem)

  # Books `player` against `opponent` at `starts_at`, which must leave a whole match inside one of the opponent's free
  # times, while neither player has another match then. The pair must not have a match already (a Cancelled one does
  # not count). Returns a Booking with the new match, or with a problem: :not_in_box, :same_player,
  # :already_matched, :league_over, :no_time, :past, :outside_league, :not_free or :clash.
  def book(player, opponent, starts_at)
    @box.with_lock do
      @players = @paired = @slots = @busy = nil
      problem = booking_problem(player, opponent, starts_at)
      next Booking.new(match: nil, problem:) if problem

      Booking.new(match: @box.matches.create!(player_one: player, player_two: opponent, scheduled_at: starts_at), problem: nil)
    end
  end

  private

  def booking_problem(player, opponent, starts_at)
    return :not_in_box unless [player, opponent].all? { |someone| players.include?(someone) }
    return :same_player if player == opponent
    return :already_matched if paired.include?(pair_key(player, opponent))
    return :league_over if @box.league.ends_on < @now.to_date
    return :no_time if starts_at.nil?
    return :past if starts_at < @now
    return :outside_league unless starts_at.between?(league_start, league_end)
    return :not_free unless slots[opponent.id].any? { |slot| starts_at >= slot.starts_at && starts_at + MATCH_LENGTH <= slot.ends_at }
    :clash if conflict?(starts_at, player, opponent)
  end

  # Start times ROUND_TO apart inside a free time, leaving a whole match before it ends, at which none of `players`
  # has another match.
  def start_times_in(slot, *players)
    times = []
    start = round_up([slot.starts_at, @now, league_start].max)
    while start + MATCH_LENGTH <= slot.ends_at && start <= league_end
      times << start unless conflict?(start, *players)
      start += ROUND_TO
    end
    times
  end

  # The earliest bookable time for any pair still to play, or nil.
  def next_pairing
    players.combination(2)
      .reject { |one, two| paired.include?(pair_key(one, two)) }
      .filter_map { |one, two| (starts_at = earliest_start(one, two)) && [one, two, starts_at] }
      .min_by { |_one, _two, starts_at| starts_at }
  end

  def earliest_start(one, two)
    latest = league_end
    slots[one.id].product(slots[two.id]).filter_map do |slot_one, slot_two|
      start = round_up([slot_one.starts_at, slot_two.starts_at, @now].max)
      finish = [slot_one.ends_at, slot_two.ends_at].min
      start = after_conflicts(start, one, two) while start && conflict?(start, one, two)
      start if start && start + MATCH_LENGTH <= finish && start <= latest
    end.min
  end

  def conflict?(start, *players)
    players.any? { |player| busy[player.id].any? { |booked| overlaps?(booked, start) } }
  end

  def after_conflicts(start, *players)
    players.flat_map { |player| busy[player.id] }
      .select { |booked| overlaps?(booked, start) }
      .map { |booked| booked + MATCH_LENGTH }
      .max
  end

  def overlaps?(booked, start)
    booked < start + MATCH_LENGTH && start < booked + MATCH_LENGTH
  end

  def round_up(time)
    seconds = ROUND_TO.to_i
    Time.zone.at((time.to_f / seconds).ceil * seconds)
  end

  def league_start = @box.league.starts_on.beginning_of_day

  def league_end = @box.league.ends_on.end_of_day

  def players
    @players ||= @box.memberships.includes(:player).order(:id).map(&:player)
  end

  def pair_key(one, two) = [one.id, two.id].sort

  def paired
    @paired ||= @box.matches.where.not(status: "cancelled")
      .pluck(:player_one_id, :player_two_id).map(&:sort).to_set
  end

  def slots
    @slots ||= Availability.where(player_id: players.map(&:id)).where(ends_at: @now..)
      .order(:starts_at).group_by(&:player_id).tap { |by_player| by_player.default = [] }
  end

  # Scheduled times already booked for each player, in any box.
  def busy
    @busy ||= begin
      ids = players.map(&:id)
      booked = Hash.new { |hash, key| hash[key] = [] }
      Match.where.not(status: "cancelled").where.not(scheduled_at: nil)
        .where(player_one_id: ids).or(Match.where.not(status: "cancelled").where.not(scheduled_at: nil).where(player_two_id: ids))
        .pluck(:player_one_id, :player_two_id, :scheduled_at)
        .each do |one, two, at|
          booked[one] << at
          booked[two] << at
        end
      booked
    end
  end
end
