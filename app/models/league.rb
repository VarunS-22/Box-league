# == Schema Information
#
# Table name: leagues
#
#  id           :uuid             not null, primary key
#  ends_on      :date             not null
#  match_format :string           default("best_of_5"), not null
#  name         :string           not null
#  starts_on    :date             not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
# Indexes
#
#  index_leagues_on_starts_on_and_id  (starts_on,id)
#
class League < ApplicationRecord
  normalizes :name, with: ->(value) { value.squish.presence }

  enum :match_format,
    {
      "best_of_5" => "best_of_5",
      "best_of_3" => "best_of_3"
    },
    default: "best_of_5",
    validate: true
  validates :match_format, presence: true

  has_many :boxes, dependent: :destroy

  scope :newest_first, -> { order(starts_on: :desc, id: :desc) }

  validates :name, presence: true
  validates :starts_on, presence: true
  validates :ends_on, presence: true
  validates :ends_on, comparison: {greater_than_or_equal_to: :starts_on}, allow_nil: true, if: :starts_on?
end
