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
FactoryBot.define do
  factory :league, class: "League" do
    name { "name" }
    starts_on { Date.new(2000, 1, 1, Date::GREGORIAN) }
    ends_on { Date.new(2000, 1, 1, Date::GREGORIAN) }
  end
end
