class Leagues::BoxesController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authorize_use_app
  before_action :authorize_administer, only: %i[new create]
  before_action :set_league
  verify_authorized

  def index
    @pagy, @boxes = pagy(:offset, @league.boxes.order(:id), limit: PAGE_LIMIT)
    @can_create_boxes = allowed_to?(:administer?, current_account, with: PlayerPolicy)
  end

  def new
    @box = @league.boxes.build
  end

  def create
    @box = @league.boxes.build(box_params)
    if @box.save
      redirect_to league_boxes_path(@league), status: :see_other,
        success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def authorize_use_app
    authorize! current_account, to: :use_app?, with: PlayerPolicy
  end

  def authorize_administer
    authorize! current_account, to: :administer?, with: PlayerPolicy
  end

  def set_league
    @league = League.find(params.expect(:league_id))
  end

  def box_params
    params.expect(box: [:name])
  end
end
