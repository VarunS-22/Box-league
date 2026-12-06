class StandingsController < ApplicationController
  before_action :authenticate
  verify_authorized

  # Standings for one box. Defaults to the signed-in player's box in the newest current league.
  def show
    authorize! current_account, to: :use_app?, with: PlayerPolicy
    @box = params[:box_id].present? ? Box.find(params[:box_id]) : default_box
    return render(:empty) if @box.nil?

    @league = @box.league
    @boxes = @league.boxes.order(:name)
    @own_box_id = current_account.memberships.where(box: @boxes).pick(:box_id)
    @standings = Standings.new(@box)
    @can_view_schedules = authorized_scope(@box.memberships, type: :active_record_relation, as: :view_schedule, with: MembershipPolicy).exists?
    @waiting = @box.matches.where(status: "awaiting_confirmation").preload(:player_one, :player_two)
  end

  private

  def default_box
    leagues = League.where(ends_on: Date.current..).order(starts_on: :desc).presence || League.newest_first
    league_ids = leagues.limit(5).ids
    current_account.memberships.joins(:box).where(boxes: {league_id: league_ids}).order(created_at: :desc).first&.box ||
      Box.where(league_id: league_ids.first).order(:name).first
  end
end
