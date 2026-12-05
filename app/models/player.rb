class Player < ApplicationRecord
  include Rodauth::Rails.model(association_options: {dependent: nil})

  normalizes :name, with: ->(value) { value.squish.presence }

  has_many :memberships, dependent: :delete_all
  has_many :availabilities, dependent: :delete_all
  has_many :score_entered_by_matches, class_name: "Match", foreign_key: "score_entered_by_id", dependent: :nullify

  validates :name, presence: true
  validates :organiser, inclusion: {in: [true, false]}
end
