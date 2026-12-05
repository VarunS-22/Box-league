require "rails_helper"

RSpec.describe "Box players forms", type: :system do
  it "toggles a record" do
    account = create(:player)

    parent_record = create(:box)

    existing_ids = Membership.pluck(:id)

    visit "/login"
    fill_in "email", with: account.email
    fill_in "password", with: "a sufficiently long password"
    find("form[action='/login']").find("[type=submit]").click
    expect(page).not_to have_current_path("/login", ignore_query: true)
    wait_for_turbo

    visit box_path(parent_record)
    within "section[aria-labelledby='memberships-collection']" do
      click_button Membership.model_name.human
    end
    wait_for_turbo

    record = Membership.where.not(id: existing_ids).sole

    expect(record.player_id).to eq(account.id)

    expect(record.box_id).to eq(parent_record.id)

    visit box_path(parent_record)
    within "section[aria-labelledby='memberships-collection']" do
      click_button I18n.t("boxes.show.collections.undo.memberships")
    end
    wait_for_turbo

    expect(Membership.exists?(record.id)).to be(false)

    visit box_path(parent_record)
    within "section[aria-labelledby='memberships-collection']" do
      click_button Membership.model_name.human
    end
    wait_for_turbo

    expect(Membership.where.not(id: existing_ids).count).to eq(1)
  end
end
