class Boxes::MatchesController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authorize_use_app
  before_action :authorize_administer, only: %i[new create new_player_one_options new_player_two_options]
  before_action :set_box
  verify_authorized

  def index
    @pagy, @matches = pagy(:offset, @box.matches.order(:id).preload(:player_one, :player_two), limit: PAGE_LIMIT)
    @can_create_matches = allowed_to?(:administer?, current_account, with: PlayerPolicy)
  end

  def new
    @match = @box.matches.build
    load_reference_options
  end

  def create
    @match = @box.matches.build(match_params)
    if @match.save
      redirect_to box_matches_path(@box), status: :see_other,
        success: t(".success")
    else
      load_reference_options
      render :new, status: :unprocessable_content
    end
  end

  def new_player_one_options
    pattern = "%#{Player.sanitize_sql_like(params[:q].to_s.delete("\0"))}%"
    # Only players in this box can play its matches (Match#players_in_box).
    players = Player.where(id: @box.memberships.select(:player_id))
      .where(Player.arel_table[:name].matches(pattern))
      .order(name: :asc, id: :asc).limit(20)
    render json: players.pluck(:name, :id).map { |label, value| {label:, value:} }
  end

  def new_player_two_options
    pattern = "%#{Player.sanitize_sql_like(params[:q].to_s.delete("\0"))}%"
    # Only players in this box can play its matches (Match#players_in_box).
    players = Player.where(id: @box.memberships.select(:player_id))
      .where(Player.arel_table[:name].matches(pattern))
      .order(name: :asc, id: :asc).limit(20)
    render json: players.pluck(:name, :id).map { |label, value| {label:, value:} }
  end

  private

  def authorize_use_app
    authorize! current_account, to: :use_app?, with: PlayerPolicy
  end

  def authorize_administer
    authorize! current_account, to: :administer?, with: PlayerPolicy
  end

  def set_box
    @box = Box.find(params.expect(:box_id))
  end

  def match_params
    params.expect(match: [:player_one_id, :player_two_id, :scheduled_at])
  end

  def load_reference_options
    @match_player_one_id_options = Player.where(id: @match.player_one_id).pluck(:name, :id)
    @match_player_two_id_options = Player.where(id: @match.player_two_id).pluck(:name, :id)
  end
end
