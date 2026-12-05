require "rails_helper"

RSpec.describe "Free time forms", type: :system do
  def sign_in(account)
    visit "/login"
    fill_in "email", with: account.email
    fill_in "password", with: "a sufficiently long password"
    find("form[action='/login']").find("[type=submit]").click
    expect(page).not_to have_current_path("/login", ignore_query: true)
    wait_for_turbo
  end

  it "adds a free time and books a match when it overlaps a box-mate's" do
    league = create(:league, starts_on: Date.current, ends_on: Date.current + 30)
    box = create(:box, league:)
    account = create(:player)
    box_mate = create(:player)
    [account, box_mate].each { |player| create(:membership, box:, player:) }
    from = 2.days.from_now.change(hour: 18)
    create(:availability, player: box_mate, starts_at: from, ends_at: from + 2.hours)

    sign_in(account)
    visit new_availability_path

    within "main form" do
      fill_in "availability[starts_at]", with: from
      fill_in "availability[ends_at]", with: from + 90.minutes
      find("[type=submit]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("availabilities.create.success"))
    expect(page).to have_content(I18n.t("availabilities.booked", count: 1))
    expect(account.availabilities.sole).to have_attributes(starts_at: from, ends_at: from + 90.minutes)
    expect(Match.sole).to have_attributes(scheduled_at: from, box:)
  end

  it "edits a free time" do
    account = create(:player)
    record = create(:availability, player: account, starts_at: Time.zone.local(2026, 12, 14, 18), ends_at: Time.zone.local(2026, 12, 14, 20))

    sign_in(account)
    visit edit_availability_path(record)

    within "main form" do
      fill_in "availability[ends_at]", with: Time.zone.local(2026, 12, 14, 21)
      find("[type=submit]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("availabilities.update.success"))
    expect(record.reload.ends_at).to eq(Time.zone.local(2026, 12, 14, 21))
  end
end
