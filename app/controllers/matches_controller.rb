class MatchesController < ApplicationController
  PAGE_LIMIT = 24
  UPCOMING_LIMIT = 50

  before_action :authenticate, only: %i[edit update reschedule]
  before_action :authorize_use_app, only: %i[index show submit_score confirm_score reject_score cancel]
  before_action :set_match, only: %i[edit update reschedule]
  verify_authorized

  def index
    # Upcoming matches soonest first, then past matches most recent first (offset pagination on the past list).
    now = Time.current
    @upcoming = Match.upcoming(now).by_time.preload(box: :league, player_one: [], player_two: []).limit(UPCOMING_LIMIT)
    @pagy, @past = pagy(:offset, Match.past(now).most_recent_first.preload(box: :league, player_one: [], player_two: []), limit: PAGE_LIMIT)
  end

  def show
    @match = Match.preload(:box, :player_one, :player_two, :score_entered_by).find(params.expect(:id))
  end

  def edit
    authorize! @match, to: :update?, with: MatchPolicy
  end

  # Pick a new time: suggestions from both players' free times, or any other time.
  def reschedule
    authorize! @match, to: :update?, with: MatchPolicy
    @suggestions = MatchMaker.new(@match.box).suggestions_for(@match)
  end

  def update
    authorize! @match, to: :update?, with: MatchPolicy
    attributes = match_params
    if params[:suggested_at].present? && params[:suggested_at] != "other"
      attributes = attributes.merge(scheduled_at: params[:suggested_at])
    end
    if @match.update(attributes)
      if params[:submit_score].present?
        submit_entered_score
      else
        redirect_to match_path(@match), status: :see_other,
          success: t(".success")
      end
    else
      render :edit, status: :unprocessable_content
    end
  end

  def submit_score
    @match = Match.find(params.expect(:id))
    authorize! @match, to: :update?, with: MatchPolicy
    submit_entered_score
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
    MatchMaker.new(@match.box).call
    redirect_to match_path(@match), status: :see_other,
      success: t(".success")
  rescue AASM::InvalidTransition
    redirect_to match_path(@match), alert: t(".refused"), status: :see_other
  rescue ActiveRecord::RecordInvalid => error
    redirect_to match_path(@match), alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  private

  # Fires submit_score as the signed-in player, explaining why when the score is not a finished match.
  def submit_entered_score
    unless @match.score_complete?
      @match.errors.add(:base, t("matches.submit_score.incomplete", best_of: @match.best_of, games: @match.games_to_win))
      return render(:edit, status: :unprocessable_content)
    end
    @match.submit_score!(current_account)
    redirect_to match_path(@match), status: :see_other,
      success: t("matches.submit_score.success", opponent: @match.opponent_of(current_account).name)
  rescue AASM::InvalidTransition
    redirect_to match_path(@match), alert: t("matches.submit_score.refused"), status: :see_other
  rescue ActiveRecord::RecordInvalid => error
    redirect_to match_path(@match), alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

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
