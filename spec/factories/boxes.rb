FactoryBot.define do
  factory :box, class: "Box" do
    sequence(:name) { |n| "name_#{n}" }
    association :league, factory: :league
  end
end
