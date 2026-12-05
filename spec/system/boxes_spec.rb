require "rails_helper"

RSpec.describe "Box forms", type: :system do
  it "edits the record through its form" do
    account = create(:player)

    account.update!(organiser: true)

    record = create(:box, name: "name")

    submitted_values = {name: "name_updated"}

    expect(record.name).not_to eq(submitted_values.fetch(:name))

    visit "/login"
    fill_in "email", with: account.email
    fill_in "password", with: "a sufficiently long password"
    find("form[action='/login']").find("[type=submit]").click
    expect(page).not_to have_current_path("/login", ignore_query: true)
    wait_for_turbo

    visit edit_box_path(record)

    within "main form" do
      fill_in "box[name]", with: submitted_values.fetch(:name)
      find("[type=submit]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("boxes.update.success"))

    expect(record.reload).to have_attributes(**submitted_values)
  end
end
