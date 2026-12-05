class AvailabilityPolicy < ApplicationPolicy
  def manage?
    user&.id.present? && record&.player_id == user.id
  end

  def read?
    user&.id.present? && record&.player_id == user.id
  end

  alias_rule :destroy?, to: :manage?

  relation_scope(:manage) do |relation|
    if user&.id.present?
      relation.where(player_id: user.id)
    else
      relation.none
    end
  end

  relation_scope(:read) do |relation|
    if user&.id.present?
      relation.where(player_id: user.id)
    else
      relation.none
    end
  end
end
