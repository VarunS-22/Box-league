class LeaguesController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authorize_use_app, only: %i[index show]
  before_action :authorize_administer, only: %i[new create edit update destroy]
  before_action :set_league, only: %i[show edit update destroy]
  verify_authorized

  def index
    relation = League.newest_first
    @pagy, @leagues = pagy(:keyset, relation, limit: PAGE_LIMIT)
  end

  def show
    @can_read_boxes = allowed_to?(:use_app?, current_account, with: PlayerPolicy)
    if @can_read_boxes
      @boxes_pagy, @boxes = pagy(:countless, @league.boxes.order(:id), page: 1, limit: 5)
    end
    if @can_read_boxes
      @can_create_boxes = allowed_to?(:administer?, current_account, with: PlayerPolicy)
    end
  end

  def new
    @league = League.new
  end

  def create
    @league = League.new(league_params)
    if @league.save
      redirect_to league_path(@league), status: :see_other,
        success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @league.update(league_params)
      redirect_to league_path(@league), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @league.destroy!
    redirect_to leagues_path, status: :see_other,
      success: t(".success", descriptor: @league.name.truncate(60))
  end

  private

  def authorize_use_app
    authorize! current_account, to: :use_app?, with: PlayerPolicy
  end

  def authorize_administer
    authorize! current_account, to: :administer?, with: PlayerPolicy
  end

  def set_league
    @league = League.find(params.expect(:id))
  end

  def league_params
    params.expect(league: [:name, :starts_on, :ends_on, :match_format])
  end
end
