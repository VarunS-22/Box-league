class Boxes::MembershipsController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authorize_use_app
  before_action :set_box
  verify_authorized

  def index
    @pagy, @memberships = pagy(:offset, @box.memberships.order(:id).preload(:player), limit: PAGE_LIMIT)
    @can_view_schedules = authorized_scope(@box.memberships, type: :active_record_relation, as: :view_schedule, with: MembershipPolicy).exists?
    new_membership = @box.memberships.build
    new_membership.player = current_account
    @can_create_memberships = allowed_to?(:manage?, new_membership, with: MembershipPolicy)
    own_membership = @box.memberships.find_by(player: current_account) if current_account
    @own_membership = own_membership if own_membership && allowed_to?(:destroy?, own_membership, with: MembershipPolicy)
  end

  def create
    @membership = @box.memberships.build
    @membership.player = current_account
    authorize! @membership, to: :manage?, with: MembershipPolicy
    if @membership.save
      MatchMaker.new(@box).call
      redirect_to box_path(@box), status: :see_other
    else
      redirect_to box_path(@box), alert: @membership.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  def authorize_use_app
    authorize! current_account, to: :use_app?, with: PlayerPolicy
  end

  def set_box
    @box = Box.find(params.expect(:box_id))
  end
end
