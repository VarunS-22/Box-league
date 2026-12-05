require "rails_helper"

RSpec.describe "League forms", type: :system do
  it "creates a record through its form" do
    account = create(:player)

    account.update!(organiser: true)

    existing_ids = League.pluck(:id)

    submitted_values = {name: "name", starts_on: Date.new(2000, 1, 1, Date::GREGORIAN), ends_on: Date.new(2000, 1, 1, Date::GREGORIAN), match_format: "best_of_5"}

    visit "/login"
    fill_in "email", with: account.email
    fill_in "password", with: "a sufficiently long password"
    find("form[action='/login']").find("[type=submit]").click
    expect(page).not_to have_current_path("/login", ignore_query: true)
    wait_for_turbo

    visit new_league_path

    within "main form" do
      fill_in "league[name]", with: submitted_values.fetch(:name)
      fill_in "league[starts_on]", with: submitted_values.fetch(:starts_on)
      fill_in "league[ends_on]", with: submitted_values.fetch(:ends_on)
      find(:select, "league[match_format]").find("option[value='#{submitted_values.fetch(:match_format)}']").select_option
      find("[type=submit]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("leagues.create.success"))

    record = League.where.not(id: existing_ids).sole

    expect(record).to have_attributes(**submitted_values)
  end

  it "edits the record through its form" do
    account = create(:player)

    account.update!(organiser: true)

    record = create(:league, name: "name")

    submitted_values = {name: "name_updated", starts_on: Date.new(2000, 1, 2, Date::GREGORIAN), ends_on: Date.new(2000, 1, 2, Date::GREGORIAN), match_format: "best_of_3"}

    expect(record.name).not_to eq(submitted_values.fetch(:name))

    visit "/login"
    fill_in "email", with: account.email
    fill_in "password", with: "a sufficiently long password"
    find("form[action='/login']").find("[type=submit]").click
    expect(page).not_to have_current_path("/login", ignore_query: true)
    wait_for_turbo

    visit edit_league_path(record)

    within "main form" do
      fill_in "league[name]", with: submitted_values.fetch(:name)
      fill_in "league[starts_on]", with: submitted_values.fetch(:starts_on)
      fill_in "league[ends_on]", with: submitted_values.fetch(:ends_on)
      find(:select, "league[match_format]").find("option[value='#{submitted_values.fetch(:match_format)}']").select_option
      find("[type=submit]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("leagues.update.success"))

    expect(record.reload).to have_attributes(**submitted_values)
  end
end
