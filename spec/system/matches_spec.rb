require "rails_helper"

RSpec.describe "Match forms", type: :system do
  def sign_in(account)
    visit "/login"
    fill_in "email", with: account.email
    fill_in "password", with: "a sufficiently long password"
    find("form[action='/login']").find("[type=submit]").click
    expect(page).not_to have_current_path("/login", ignore_query: true)
    wait_for_turbo
  end

  # The score form replaces the generated edit form: it takes games only (Reschedule changes the time), says
  # live whether the match is over, and submits the score for the opponent to confirm.
  it "enters a best-of-5 score, shows when the match is over, and submits it" do
    account = create(:player, name: "Demo")
    record = create(:match, player_one: account, scheduled_at: Time.zone.local(2026, 12, 7, 18, 30))

    sign_in(account)
    visit edit_match_path(record)

    within "main form" do
      expect(page).to have_field("match[game_5_player_one]", disabled: true)
      expect(find("[type=submit][name=submit_score]")).to be_disabled

      fill_in "match[game_1_player_one]", with: 11
      fill_in "match[game_1_player_two]", with: 6
      fill_in "match[game_2_player_one]", with: 14
      fill_in "match[game_2_player_two]", with: 12
      fill_in "match[game_3_player_one]", with: 9
      fill_in "match[game_3_player_two]", with: 11
      expect(page).to have_content(I18n.t("matches.edit_form.live.next_game", game: 4))

      fill_in "match[game_4_player_one]", with: 11
      fill_in "match[game_4_player_two]", with: 10
      expect(page).to have_content("4: 11–10")

      fill_in "match[game_4_player_two]", with: 7
      expect(page).to have_content(I18n.t("matches.edit_form.live.over", winner: "Demo", score: "3–1"))
      expect(page).to have_field("match[game_5_player_one]", disabled: true)

      find("[type=submit][name=submit_score]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("matches.submit_score.success", opponent: record.player_two.name))
    record.reload
    expect(record).to be_awaiting_confirmation
    expect(record.score_entered_by).to eq(account)
    expect(record.games_won).to eq(one: 3, two: 1)
  end

  it "reschedules to another time" do
    account = create(:player)
    record = create(:match, player_one: account, scheduled_at: Time.zone.local(2026, 12, 7, 18, 30))

    sign_in(account)
    visit reschedule_match_path(record)

    within "main form" do
      choose I18n.t("matches.reschedule.other")
      fill_in "match[scheduled_at]", with: Time.zone.local(2026, 12, 12, 10)
      find("[type=submit]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("matches.update.success"))
    expect(record.reload.scheduled_at).to eq(Time.zone.local(2026, 12, 12, 10))
  end
end
