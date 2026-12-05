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
FactoryBot.define do
  factory :player, class: "Player" do
    name { "name" }
    sequence(:email) { |n| "person#{n}@example.com" }
    password { "a sufficiently long password" }
    account_status { 2 }
  end
end
