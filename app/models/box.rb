class Box < ApplicationRecord
  normalizes :name, with: ->(value) { value.squish.presence }

  attr_readonly :league_id
  belongs_to :league
  has_many :memberships, dependent: :delete_all
  has_many :matches, dependent: :destroy

  validates :name, presence: true
  validates :name, uniqueness: {scope: :league_id}
end
