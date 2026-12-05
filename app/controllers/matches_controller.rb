class MatchesController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate, only: %i[edit update]
  before_action :authorize_use_app, only: %i[index show confirm_score reject_score cancel]
  before_action :set_match, only: %i[edit update]
  verify_authorized

  def index
    relation = Match.by_time.preload(:box, :player_one, :player_two)
    @pagy, @matches = pagy(
      :keyset, relation, limit: PAGE_LIMIT,
      pre_serialize: ->(attributes) do
        attributes["scheduled_at"] = attributes["scheduled_at"].iso8601(6)
      end
    )
  end

  def show
    @match = Match.preload(:box, :player_one, :player_two, :score_entered_by).find(params.expect(:id))
  end

  def edit
    authorize! @match, to: :update?, with: MatchPolicy
  end

  def update
    authorize! @match, to: :update?, with: MatchPolicy
    if @match.update(match_params)
      redirect_to match_path(@match), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def confirm_score
    @match = Match.find(params.expect(:id))
    authorize! @match, to: :confirm_score?, with: MatchPolicy
    @match.confirm_score!
    redirect_to match_path(@match), status: :see_other,
      success: t(".success")
  rescue AASM::InvalidTransition
    redirect_to match_path(@match), alert: t(".refused"), status: :see_other
  rescue ActiveRecord::RecordInvalid => error
    redirect_to match_path(@match), alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  def reject_score
    @match = Match.find(params.expect(:id))
    authorize! @match, to: :confirm_score?, with: MatchPolicy
    @match.reject_score!
    redirect_to match_path(@match), status: :see_other,
      success: t(".success")
  rescue AASM::InvalidTransition
    redirect_to match_path(@match), alert: t(".refused"), status: :see_other
  rescue ActiveRecord::RecordInvalid => error
    redirect_to match_path(@match), alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  def cancel
    @match = Match.find(params.expect(:id))
    authorize! @match, to: :update?, with: MatchPolicy
    @match.cancel!
    redirect_to match_path(@match), status: :see_other,
      success: t(".success")
  rescue AASM::InvalidTransition
    redirect_to match_path(@match), alert: t(".refused"), status: :see_other
  rescue ActiveRecord::RecordInvalid => error
    redirect_to match_path(@match), alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  private

  def authorize_use_app
    authorize! current_account, to: :use_app?, with: PlayerPolicy
  end

  def set_match
    @match = authorized_scope(Match.all, type: :active_record_relation, as: :update, with: MatchPolicy).find(params.expect(:id))
  end

  def match_params
    params.expect(match: [:scheduled_at, :game_1_player_one, :game_1_player_two, :game_2_player_one, :game_2_player_two, :game_3_player_one, :game_3_player_two, :game_4_player_one, :game_4_player_two, :game_5_player_one, :game_5_player_two])
  end
end
