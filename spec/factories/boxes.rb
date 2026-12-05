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
FactoryBot.define do
  factory :box, class: "Box" do
    sequence(:name) { |n| "name_#{n}" }
    association :league, factory: :league
  end
end
