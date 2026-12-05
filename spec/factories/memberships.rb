FactoryBot.define do
  factory :membership, class: "Membership" do
    association :box, factory: :box
    association :player, factory: :player
  end
end
