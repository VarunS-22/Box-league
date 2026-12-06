class MembershipPolicy < ApplicationPolicy
  def manage?
    user&.id.present? && record&.player_id == user.id
  end

  # See a box player's free times and upcoming matches: players in the same box, and organisers.
  def view_schedule?
    user&.id.present? && record.present? && (user.organiser? || in_same_box?)
  end

  # Book a match with a box player inside their free times: another player in the same box, while the league runs.
  def book?
    user&.id.present? && record.present? && record.player_id != user.id && in_same_box? &&
      record.box.league.ends_on >= Date.current
  end

  alias_rule :destroy?, to: :manage?

  relation_scope(:manage) do |relation|
    if user&.id.present?
      relation.where(player_id: user.id)
    else
      relation.none
    end
  end

  relation_scope(:view_schedule) do |relation|
    if user&.id.present? && user.organiser?
      relation
    elsif user&.id.present?
      relation.where(box_id: Membership.where(player_id: user.id).select(:box_id))
    else
      relation.none
    end
  end

  private

  def in_same_box?
    Membership.exists?(box_id: record.box_id, player_id: user.id)
  end
end
