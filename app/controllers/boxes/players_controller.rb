# A box player's page: their free times and upcoming matches. Another player in the box books a match with them by
# picking a start time inside one of their free times.
class Boxes::PlayersController < ApplicationController
  FREE_TIME_LIMIT = 20
  SCHEDULE_LIMIT = 20

  before_action :authorize_use_app
  before_action :set_membership
  verify_authorized

  def show
    authorize! @membership, to: :view_schedule?, with: MembershipPolicy
    @player = @membership.player
    @you = @player == current_account
    @in_box = @you || @box.memberships.exists?(player: current_account)
    unless @you
      @match = @box.matches.between(current_account, @player).where.not(status: "cancelled")
        .preload(:player_one, :player_two, box: :league).most_recent_first.first
    end
    @can_book = !@you && @match.nil? && allowed_to?(:book?, @membership, with: MembershipPolicy)
    @free_times = MatchMaker.new(@box).free_times_of(@player, booker: (current_account if @can_book)).first(FREE_TIME_LIMIT)
    @schedule = Match.upcoming.involving(@player).by_time.preload(:player_one, :player_two, box: :league).limit(SCHEDULE_LIMIT)
    @standing = Standings.new(@box).rows.find { |row| row.player == @player }
  end

  def book
    authorize! @membership, to: :book?, with: MembershipPolicy
    opponent = @membership.player
    booking = MatchMaker.new(@box).book(current_account, opponent, requested_start)
    if booking.match
      redirect_to match_path(booking.match), status: :see_other,
        success: t(".success", opponent: opponent.name, time: l(booking.match.scheduled_at, format: :match))
    else
      redirect_to box_player_path(@box, opponent), status: :see_other,
        alert: t(".#{booking.problem}", opponent: opponent.name)
    end
  end

  private

  def authorize_use_app
    authorize! current_account, to: :use_app?, with: PlayerPolicy
  end

  def set_membership
    @box = Box.preload(:league).find(params.expect(:box_id))
    @membership = @box.memberships.preload(:player).find_by!(player_id: params.expect(:id))
  end

  def requested_start
    Time.zone.iso8601(params[:starts_at].to_s)
  rescue ArgumentError
    nil
  end
end
