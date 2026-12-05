require "rails_helper"

RSpec.describe "League boxes forms", type: :system do
  it "creates a record" do
    account = create(:player)

    account.update!(organiser: true)

    parent_record = create(:league)

    existing_ids = Box.pluck(:id)

    submitted_values = {name: "name"}

    visit "/login"
    fill_in "email", with: account.email
    fill_in "password", with: "a sufficiently long password"
    find("form[action='/login']").find("[type=submit]").click
    expect(page).not_to have_current_path("/login", ignore_query: true)
    wait_for_turbo

    visit new_league_box_path(parent_record)

    within "main form" do
      fill_in "box[name]", with: submitted_values.fetch(:name)
      find("[type=submit]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("leagues.boxes.create.success"))

    record = Box.where.not(id: existing_ids).sole

    expect(record).to have_attributes(**submitted_values)

    expect(record.league_id).to eq(parent_record.id)
  end
end
