require "rails_helper"

RSpec.describe "Box matches forms", type: :system do
  it "creates a record" do
    account = create(:player)

    account.update!(organiser: true)

    parent_record = create(:box)

    # A match needs two different players from its box (Match#players_differ, Match#players_in_box).
    selected_player_one = create(:player, name: "name_updated")

    selected_player_two = create(:player, name: "second_player")

    [selected_player_one, selected_player_two].each { |player| create(:membership, box: parent_record, player:) }

    existing_ids = Match.pluck(:id)

    submitted_values = {player_one_id: selected_player_one.id, player_two_id: selected_player_two.id, scheduled_at: Time.zone.local(2000, 1, 1)}

    visit "/login"
    fill_in "email", with: account.email
    fill_in "password", with: "a sufficiently long password"
    find("form[action='/login']").find("[type=submit]").click
    expect(page).not_to have_current_path("/login", ignore_query: true)
    wait_for_turbo

    visit new_box_match_path(parent_record)

    within "main form" do
      reference_field = find(:select, "match[player_one_id]", visible: :all, disabled: true)
      reference_trigger = find_by_id(reference_field["data-enhanced-id"])
      reference_trigger.click
      expect(reference_trigger).to match_selector("[aria-expanded=true][aria-controls]")
      reference_popup = page.document.find_by_id(reference_trigger["aria-controls"])
      reference_popup.find("input").send_keys(selected_player_one.name)
      reference_popup.find("[role=option]", text: selected_player_one.name, exact_text: true).click
      expect(reference_trigger).to match_selector("[aria-expanded=false]")
      reference_field = find(:select, "match[player_two_id]", visible: :all, disabled: true)
      reference_trigger = find_by_id(reference_field["data-enhanced-id"])
      reference_trigger.click
      expect(reference_trigger).to match_selector("[aria-expanded=true][aria-controls]")
      reference_popup = page.document.find_by_id(reference_trigger["aria-controls"])
      reference_popup.find("input").send_keys(selected_player_two.name)
      reference_popup.find("[role=option]", text: selected_player_two.name, exact_text: true).click
      expect(reference_trigger).to match_selector("[aria-expanded=false]")
      fill_in "match[scheduled_at]", with: submitted_values.fetch(:scheduled_at)
      find("[type=submit]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("boxes.matches.create.success"))

    record = Match.where.not(id: existing_ids).sole

    expect(record).to have_attributes(**submitted_values)

    expect(record.box_id).to eq(parent_record.id)
  end
end
