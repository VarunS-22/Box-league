class MatchPolicy < ApplicationPolicy
  def update?
    user&.id.present? &&
      (record&.player_one_id == user.id || record&.player_two_id == user.id) &&
      record&.status == "scheduled"
  end

  def confirm_score?
    user&.id.present? &&
      record.present? &&
      (record.player_one_id == user.id || record.player_two_id == user.id) &&
      !record.score_entered_by_id.nil? && record.score_entered_by_id != user.id
  end

  relation_scope(:update) do |relation|
    if user&.id.present?
      relation.and(relation.where(player_one_id: user.id).or(relation.where(player_two_id: user.id)))
        .where(status: "scheduled")
    else
      relation.none
    end
  end

  relation_scope(:confirm_score) do |relation|
    if user&.id.present?
      relation.and(relation.where(player_one_id: user.id).or(relation.where(player_two_id: user.id)))
        .where.not(score_entered_by_id: user.id)
    else
      relation.none
    end
  end
end
