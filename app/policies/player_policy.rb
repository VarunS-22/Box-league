class PlayerPolicy < ApplicationPolicy
  def administer?
    record&.organiser == true
  end

  def read?
    user&.id.present? && record == user
  end

  def use_app?
    user&.id.present? && record == user
  end

  def update?
    user&.id.present? && record == user
  end

  relation_scope(:read) do |relation|
    if user&.id.present?
      relation.where(id: user.id)
    else
      relation.none
    end
  end

  relation_scope(:update) do |relation|
    if user&.id.present?
      relation.where(id: user.id)
    else
      relation.none
    end
  end
end
