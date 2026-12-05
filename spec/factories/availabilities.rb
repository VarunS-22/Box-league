FactoryBot.define do
  factory :availability, class: "Availability" do
    starts_at { Time.utc(2000, 1, 1) }
    ends_at { Time.utc(2000, 1, 2) }
    association :player, factory: :player
  end
end
