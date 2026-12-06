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
class Match < ApplicationRecord
  include AASM

  # A page's button fires this machine's events, so each event's bang method first locks and reloads
  # its record. A request that loaded an older state decides from the stored one, and is refused when
  # the event cannot leave it. Save a record's other changes before calling a bang method on it,
  # because locking a record with unsaved changes raises.
  aasm :status, column: :status, no_direct_assignment: true, requires_lock: true do
    state :scheduled, initial: true
    state :awaiting_confirmation
    state :played
    state :cancelled
    # submit_score!(player): the player who pressed Submit score; allowed only once the games entered
    # make a finished match under the League's Match format.
    event :submit_score do
      transitions from: :scheduled, to: :awaiting_confirmation,
        guard: :score_submittable_by?, after: :record_score_entry
    end
    event :confirm_score do
      transitions from: :awaiting_confirmation, to: :played, after: -> { self.score_confirmed_at = Time.current }
    end
    event :reject_score do
      transitions from: :awaiting_confirmation, to: :scheduled, after: -> { self.score_entered_at = nil }
    end
    event :cancel do
      transitions from: :scheduled, to: :cancelled
    end
  end

  attr_readonly :box_id
  belongs_to :box
  belongs_to :player_one, class_name: "Player"
  belongs_to :player_two, class_name: "Player"
  belongs_to :score_entered_by, class_name: "Player", optional: true

  GAMES = (1..5)

  # Scheduled time earliest first, unscheduled matches last, then id.
  scope :by_time, -> { order(arel_table[:scheduled_at].asc.nulls_last, arel_table[:id].asc) }
  scope :counted, -> { where(status: "played") }
  # Upcoming: still to be played, at a time not yet passed or not yet set. Past: everything else (played, scores
  # waiting for confirmation, cancelled, and scheduled matches whose time has gone by without a score).
  scope :upcoming, ->(now = Time.current) {
    where(status: "scheduled").where(arel_table[:scheduled_at].eq(nil).or(arel_table[:scheduled_at].gteq(now)))
  }
  scope :past, ->(now = Time.current) {
    where.not(status: "scheduled").or(where(status: "scheduled").where(arel_table[:scheduled_at].lt(now)))
  }
  scope :involving, ->(player) { where(player_one: player).or(where(player_two: player)) }
  scope :between, ->(one, two) { where(player_one: one, player_two: two).or(where(player_one: two, player_two: one)) }
  scope :most_recent_first, -> { order(arel_table[:scheduled_at].desc.nulls_last, arel_table[:id].desc) }

  validates :game_1_player_one, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
  validates :game_1_player_two, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
  validates :game_2_player_one, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
  validates :game_2_player_two, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
  validates :game_3_player_one, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
  validates :game_3_player_two, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
  validates :game_4_player_one, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
  validates :game_4_player_two, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
  validates :game_5_player_one, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
  validates :game_5_player_two, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
  validate :squash_score
  validate :players_differ
  validate :players_in_box

  def self.score_attribute(game, side) = :"game_#{game}_player_#{side}"

  # The games entered so far, in order, as [player one's points, player two's points]; blank games are nil.
  def game_scores
    GAMES.map do |game|
      one = public_send(self.class.score_attribute(game, :one))
      two = public_send(self.class.score_attribute(game, :two))
      (one.nil? && two.nil?) ? nil : [one, two]
    end
  end

  # "3–1 · 11–7, 9–11, 12–10, 11–8", from Player 1's side; nil before any game is entered.
  def score_summary
    games = game_scores.compact.select { |one, two| one && two }
    return if games.empty?
    won = games_won
    "#{won[:one]}–#{won[:two]} · #{games.map { |one, two| "#{one}–#{two}" }.join(", ")}"
  end

  def overdue?(now = Time.current)
    scheduled? && scheduled_at.present? && scheduled_at < now
  end

  def best_of
    box&.league&.best_of_3? ? 3 : 5
  end

  def games_to_win = (best_of / 2) + 1

  def participant?(player)
    player.present? && [player_one_id, player_two_id].include?(player.id)
  end

  def opponent_of(player)
    (player&.id == player_one_id) ? player_two : player_one
  end

  def squash_score_card = SquashScore.new(game_scores, best_of:)

  # Games won by each side, counting only finished games in order.
  def games_won = squash_score_card.won

  def games_won_by(player)
    return 0 unless participant?(player)
    games_won[(player.id == player_one_id) ? :one : :two]
  end

  def winner
    return unless score_complete?
    (games_won[:one] > games_won[:two]) ? player_one : player_two
  end

  def loser
    return unless score_complete?
    opponent_of(winner)
  end

  # A finished match: every entered game is valid and one player has won enough games.
  def score_complete? = squash_score_card.complete?

  private

  def score_submittable_by?(player = nil)
    participant?(player) && score_complete?
  end

  def record_score_entry(player = nil)
    self.score_entered_at = Time.current
    self.score_entered_by = player
  end

  # match.squash_score: every game entered is a finished squash game, games go in order with no gaps,
  # and nothing is entered after one player has won the match (2 games in Best of 3, 3 in Best of 5).
  def squash_score
    squash_score_card.problems.each do |game, message|
      attribute = game ? self.class.score_attribute(game, :one) : :base
      errors.add(attribute, :squash_score, message:)
    end
  end

  def in_membership?(membership, player)
    player.persisted? ? membership.player_id == player.id : membership.player.equal?(player)
  end

  def players_differ
    return if player_one.nil? || player_one != player_two
    errors.add(:player_two, :same_as_player_one, message: I18n.t("activerecord.errors.models.match.same_player"))
  end

  def players_in_box
    return if box.nil?
    return unless new_record? || will_save_change_to_player_one_id? || will_save_change_to_player_two_id?
    {player_one: player_one, player_two: player_two}.each do |attribute, player|
      next if player.nil? || box.memberships.any? { |membership| in_membership?(membership, player) }
      errors.add(attribute, :not_in_box, message: I18n.t("activerecord.errors.models.match.not_in_box", name: player.name))
    end
  end
end
