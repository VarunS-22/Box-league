# Squash scoring for a match of best of 3 or best of 5 games (point-a-rally to 11).
#
# A game is finished when the winner has at least 11 points and leads by 2 or more; a game that goes past 11
# ends exactly 2 apart (11-9, 12-10, 14-12 finished; 11-10, 10-8, 14-10 not).
class SquashScore
  def self.finished_game?(one, two)
    return false if one.nil? || two.nil?
    high, low = [one, two].max, [one, two].min
    high >= 11 && high - low >= 2 && (high == 11 || high - low == 2)
  end

  attr_reader :games, :best_of

  # games: up to five [one, two] pairs or nil for a blank game.
  def initialize(games, best_of:)
    @games = games
    @best_of = best_of
  end

  def games_to_win = (best_of / 2) + 1

  def won
    tally = {one: 0, two: 0}
    games.each do |score|
      break if score.nil? || !self.class.finished_game?(*score)
      tally[(score[0] > score[1]) ? :one : :two] += 1
    end
    tally
  end

  def complete?
    problems.empty? && won.values.max == games_to_win
  end

  # Where the match stands, for the live status on the score form.
  # :over, :next_game (with the game number), or :problem.
  def status
    return [:problem, problems.first] if problems.any?
    return [:over, nil] if complete?
    [:next_game, games.index(nil)&.+(1)]
  end

  # [game number or nil, message] for each broken rule.
  def problems
    list = []
    seen_blank = false
    tally = {one: 0, two: 0}
    games.each_with_index do |score, index|
      game = index + 1
      if score.nil?
        seen_blank = true
        next
      end
      one, two = score
      if game > best_of
        list << [game, I18n.t("squash_score.beyond_format", game:, best_of:)]
      elsif seen_blank
        list << [game, I18n.t("squash_score.gap", game:)]
      elsif tally.values.max == games_to_win
        list << [game, I18n.t("squash_score.after_win", game:)]
      elsif one.nil? || two.nil?
        list << [game, I18n.t("squash_score.both_scores", game:)]
      elsif !self.class.finished_game?(one, two)
        list << [game, I18n.t("squash_score.unfinished", game:, one:, two:)]
      else
        tally[(one > two) ? :one : :two] += 1
      end
    end
    list
  end
end
