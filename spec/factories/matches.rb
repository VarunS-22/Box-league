FactoryBot.define do
  factory :match, class: "Match" do
    association :box, factory: :box
    association :player_one, factory: :player
    association :player_two, factory: :player
  end
end
