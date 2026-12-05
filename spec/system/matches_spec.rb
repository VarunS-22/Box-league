require "rails_helper"

RSpec.describe "Match forms", type: :system do
  it "edits the record through its form" do
    account = create(:player)

    record = create(:match, player_one: account, scheduled_at: Time.utc(2000, 1, 1))

    submitted_values = {scheduled_at: Time.utc(2001, 1, 1), game_1_player_one: 2, game_1_player_two: 2, game_2_player_one: 2, game_2_player_two: 2, game_3_player_one: 2, game_3_player_two: 2, game_4_player_one: 2, game_4_player_two: 2, game_5_player_one: 2, game_5_player_two: 2}

    expect(record.scheduled_at).not_to eq(submitted_values.fetch(:scheduled_at))

    visit "/login"
    fill_in "email", with: account.email
    fill_in "password", with: "a sufficiently long password"
    find("form[action='/login']").find("[type=submit]").click
    expect(page).not_to have_current_path("/login", ignore_query: true)
    wait_for_turbo

    visit edit_match_path(record)

    within "main form" do
      fill_in "match[scheduled_at]", with: submitted_values.fetch(:scheduled_at)
      fill_in "match[game_1_player_one]", with: submitted_values.fetch(:game_1_player_one)
      fill_in "match[game_1_player_two]", with: submitted_values.fetch(:game_1_player_two)
      fill_in "match[game_2_player_one]", with: submitted_values.fetch(:game_2_player_one)
      fill_in "match[game_2_player_two]", with: submitted_values.fetch(:game_2_player_two)
      fill_in "match[game_3_player_one]", with: submitted_values.fetch(:game_3_player_one)
      fill_in "match[game_3_player_two]", with: submitted_values.fetch(:game_3_player_two)
      fill_in "match[game_4_player_one]", with: submitted_values.fetch(:game_4_player_one)
      fill_in "match[game_4_player_two]", with: submitted_values.fetch(:game_4_player_two)
      fill_in "match[game_5_player_one]", with: submitted_values.fetch(:game_5_player_one)
      fill_in "match[game_5_player_two]", with: submitted_values.fetch(:game_5_player_two)
      find("[type=submit]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("matches.update.success"))

    expect(record.reload).to have_attributes(**submitted_values)
  end
end
