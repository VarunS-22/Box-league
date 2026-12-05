class MembershipsController < ApplicationController
  before_action :authenticate
  verify_authorized

  def destroy
    @membership = authorized_scope(Membership.all, type: :active_record_relation, as: :manage, with: MembershipPolicy).find(params.expect(:id))
    authorize! @membership, to: :destroy?, with: MembershipPolicy
    destination = box_path(@membership.box_id)
    @membership.destroy!
    redirect_to destination, status: :see_other
  end
end
