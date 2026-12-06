class BoxesController < ApplicationController
  before_action :authorize_use_app, only: %i[show]
  before_action :authorize_administer, only: %i[edit update destroy]
  before_action :set_box, only: %i[edit update destroy]
  verify_authorized

  def show
    @box = Box.preload(:league).find(params.expect(:id))

    @can_read_memberships = allowed_to?(:use_app?, current_account, with: PlayerPolicy)
    if @can_read_memberships
      @memberships_pagy, @memberships = pagy(:countless, @box.memberships.order(:id).preload(:player), page: 1, limit: 5)
      @can_view_schedules = authorized_scope(@box.memberships, type: :active_record_relation, as: :view_schedule, with: MembershipPolicy).exists?
    end

    @can_read_matches = allowed_to?(:use_app?, current_account, with: PlayerPolicy)
    if @can_read_matches
      @matches_pagy, @matches = pagy(:countless, @box.matches.order(:id).preload(:player_one, :player_two), page: 1, limit: 5)
    end
    if @can_read_memberships
      new_membership = @box.memberships.build
      new_membership.player = current_account
      @can_create_memberships = allowed_to?(:manage?, new_membership, with: MembershipPolicy)
      own_membership = @box.memberships.find_by(player: current_account) if current_account
      @own_membership = own_membership if own_membership && allowed_to?(:destroy?, own_membership, with: MembershipPolicy)
    end
    if @can_read_matches
      @can_create_matches = allowed_to?(:administer?, current_account, with: PlayerPolicy)
    end
  end

  def edit
  end

  def update
    if @box.update(box_params)
      redirect_to box_path(@box), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    destination = allowed_to?(:use_app?, current_account, with: PlayerPolicy) ? league_path(@box.league) : root_path
    @box.destroy!
    redirect_to destination, status: :see_other,
      success: t(".success", descriptor: @box.name.truncate(60))
  end

  private

  def authorize_use_app
    authorize! current_account, to: :use_app?, with: PlayerPolicy
  end

  def authorize_administer
    authorize! current_account, to: :administer?, with: PlayerPolicy
  end

  def set_box
    @box = Box.find(params.expect(:id))
  end

  def box_params
    params.expect(box: [:name])
  end
end
