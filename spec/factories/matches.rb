# == Schema Information
#
# Table name: matches
#
#  id                  :uuid             not null, primary key
#  game_1_player_one   :integer
#  game_1_player_two   :integer
#  game_2_player_one   :integer
#  game_2_player_two   :integer
#  game_3_player_one   :integer
#  game_3_player_two   :integer
#  game_4_player_one   :integer
#  game_4_player_two   :integer
#  game_5_player_one   :integer
#  game_5_player_two   :integer
#  scheduled_at        :datetime
#  score_confirmed_at  :datetime
#  score_entered_at    :datetime
#  status              :string           not null
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  box_id              :uuid             not null
#  player_one_id       :uuid             not null
#  player_two_id       :uuid             not null
#  score_entered_by_id :uuid
#
# Indexes
#
#  index_matches_on_box_id                          (box_id)
#  index_matches_on_player_one_id                   (player_one_id)
#  index_matches_on_player_two_id                   (player_two_id)
#  index_matches_on_scheduled_at_nulls_last_and_id  (scheduled_at,id)
#  index_matches_on_score_entered_by_id             (score_entered_by_id)
#
# Foreign Keys
#
#  fk_rails_...  (box_id => boxes.id)
#  fk_rails_...  (player_one_id => players.id)
#  fk_rails_...  (player_two_id => players.id)
#  fk_rails_...  (score_entered_by_id => players.id)
#
FactoryBot.define do
  factory :match, class: "Match" do
    association :box, factory: :box
    association :player_one, factory: :player
    association :player_two, factory: :player

    # A Match's players must belong to its Box.
    after(:build) do |match|
      next if match.box.nil?
      [match.player_one, match.player_two].compact.each do |player|
        next if match.box.memberships.any? { |membership| membership.player == player }
        match.box.memberships.build(player:)
      end
    end

    after(:create) do |match|
      match.box&.memberships&.each { |membership| membership.save! if membership.new_record? }
    end

    # A finished best-of-5 score: Player 1 wins 3-1.
    trait :with_finished_score do
      game_1_player_one { 11 }
      game_1_player_two { 7 }
      game_2_player_one { 9 }
      game_2_player_two { 11 }
      game_3_player_one { 12 }
      game_3_player_two { 10 }
      game_4_player_one { 11 }
      game_4_player_two { 8 }
    end
  end
end
