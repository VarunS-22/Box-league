# == Schema Information
#
# Table name: boxes
#
#  id         :uuid             not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  league_id  :uuid             not null
#
# Indexes
#
#  index_boxes_on_league_id_and_name  (league_id,name) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (league_id => leagues.id)
#
class Box < ApplicationRecord
  normalizes :name, with: ->(value) { value.squish.presence }

  attr_readonly :league_id
  belongs_to :league
  has_many :memberships, dependent: :delete_all
  has_many :matches, dependent: :destroy

  validates :name, presence: true
  validates :name, uniqueness: {scope: :league_id}
end
