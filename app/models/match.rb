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

  scope :by_time, -> {
    Kernel.raise NotImplementedError,
      "match.by_time is not written yet. README.md describes it; spec/models/match_spec.rb has a placeholder example for it."
  }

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

  def submit_score
    Kernel.raise NotImplementedError,
      "match.status.submit_score is not written yet. README.md describes it; spec/models/match_state_machine_spec.rb covers it and has a placeholder example for the rest."
  end

  def submit_score!
    Kernel.raise NotImplementedError,
      "match.status.submit_score is not written yet. README.md describes it; spec/models/match_state_machine_spec.rb covers it and has a placeholder example for the rest."
  end

  def may_submit_score?
    Kernel.raise NotImplementedError,
      "match.status.submit_score is not written yet. README.md describes it; spec/models/match_state_machine_spec.rb covers it and has a placeholder example for the rest."
  end

  private

  # The Plan leaves the Validation match.squash_score to you
  # (/application/entities/5/validations/0 in .firstdraft/submitted-foundation-plan.json).
  # Add an error when a record breaks it. Its spec belongs in spec/models/match_spec.rb;
  # README.md lists it under Behavior to write.
  def squash_score
  end
end
