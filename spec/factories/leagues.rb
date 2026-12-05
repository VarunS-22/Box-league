FactoryBot.define do
  factory :league, class: "League" do
    name { "name" }
    starts_on { Date.new(2000, 1, 1, Date::GREGORIAN) }
    ends_on { Date.new(2000, 1, 1, Date::GREGORIAN) }
  end
end
