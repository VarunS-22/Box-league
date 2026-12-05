# == Schema Information
#
# Table name: players
#
#  id             :uuid             not null, primary key
#  account_status :integer          default(2), not null
#  email          :string(254)      not null
#  name           :string           not null
#  organiser      :boolean          default(FALSE), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
# Indexes
#
#  players_email_unique  (email) UNIQUE
#
class Player < ApplicationRecord
  include Rodauth::Rails.model(association_options: {dependent: nil})

  normalizes :name, with: ->(value) { value.squish.presence }

  has_many :memberships, dependent: :delete_all
  has_many :availabilities, dependent: :delete_all
  has_many :score_entered_by_matches, class_name: "Match", foreign_key: "score_entered_by_id", dependent: :nullify

  validates :name, presence: true
  validates :organiser, inclusion: {in: [true, false]}
end
