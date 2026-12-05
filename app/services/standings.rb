# Standings for one Box, from its Played (confirmed) matches only.
# 3 points for a win, 1 for a loss; ordered by points, then game difference. Players still level share a place.
class Standings
  WIN_POINTS = 3
  LOSS_POINTS = 1

  Row = Struct.new(:place, :player, :played, :won, :lost, :games_won, :games_lost) do
    def points = (won * WIN_POINTS) + (lost * LOSS_POINTS)
    def game_difference = games_won - games_lost
    def sort_key = [-points, -game_difference]
  end

  def initialize(box)
    @box = box
  end

  def matches_played = played_matches.size

  # Every pair in the box plays once.
  def matches_total
    count = @box.memberships.size
    count * (count - 1) / 2
  end

  def rows
    @rows ||= begin
      rows = players.map { |player| tally(player) }.sort_by { |row| [row.sort_key, row.player.name.downcase] }
      rows.each_with_index do |row, index|
        previous = rows[index - 1] if index.positive?
        row.place = (previous && previous.sort_key == row.sort_key) ? previous.place : index + 1
      end
    end
  end

  private

  def players
    @players ||= @box.memberships.includes(:player).map(&:player)
  end

  def played_matches
    @played_matches ||= @box.matches.counted.to_a
  end

  def tally(player)
    row = Row.new(player:, played: 0, won: 0, lost: 0, games_won: 0, games_lost: 0)
    played_matches.each do |match|
      next unless match.participant?(player) && match.score_complete?
      row.played += 1
      (match.winner == player) ? row.won += 1 : row.lost += 1
      row.games_won += match.games_won_by(player)
      row.games_lost += match.games_won_by(match.opponent_of(player))
    end
    row
  end
end
