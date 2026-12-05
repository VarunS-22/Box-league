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

  private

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
