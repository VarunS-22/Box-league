require "rails_helper"

RSpec.describe "Box players", type: :request do
  it "create persists the submitted values" do
    user = create(:player)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {}
    other_parent = create(:box)
    other_user = create(:player)
    existing_ids = Membership.pluck(:id)
    expect {
      post box_memberships_path(parent_record), params: {membership: submitted_values.merge(box_id: other_parent.id, player_id: other_user.id)}
    }.to change(Membership, :count).by(1)
    record = Membership.where.not(id: existing_ids).sole
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(record.box_id).to eq(parent_record.id)
    expect(record.player_id).to eq(user.id)
  end

  it "toggles the signed-in account's Membership" do
    user = create(:player)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {}
    other_parent = create(:box)
    other_user = create(:player)
    existing_ids = Membership.pluck(:id)
    expect {
      post box_memberships_path(parent_record), params: {membership: submitted_values.merge(box_id: other_parent.id, player_id: other_user.id)}
    }.to change(Membership, :count).by(1)
    record = Membership.where.not(id: existing_ids).sole
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(record.box_id).to eq(parent_record.id)
    expect(record.player_id).to eq(user.id)
    get box_path(parent_record)
    expect(response.body).to include(%(action="#{membership_path(record)}"))
    expected_destination = box_path(record.box_id)
    expect {
      delete membership_path(record)
    }.to change(Membership, :count).by(-1)
    expect(response).to redirect_to(expected_destination)
    get box_path(parent_record)
    expect(response.body).to include(%(action="#{box_memberships_path(parent_record)}"))
    expect {
      post box_memberships_path(parent_record)
    }.to change(Membership, :count).by(1)
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:box)
    submitted_values = {}
    expect {
      post box_memberships_path(parent_record), params: {membership: submitted_values}
    }.not_to change(Membership, :count)
    expect(response).to redirect_to("/login")
  end

  it "create books matches with box-mates whose free times overlap" do
    league = create(:league, starts_on: Date.current, ends_on: Date.current + 30)
    box = create(:box, league:)
    box_mate = create(:player)
    create(:membership, box:, player: box_mate)
    user = create(:player)
    from = 2.days.from_now.change(hour: 18)
    [user, box_mate].each { |player| create(:availability, player:, starts_at: from, ends_at: from + 1.hour) }
    post "/login", params: {email: user.email, password: "a sufficiently long password"}

    expect { post box_memberships_path(box) }.to change(Match, :count).by(1)
    expect(Match.sole.scheduled_at).to eq(from)
  end

  it "create refuses a second box in the same league" do
    league = create(:league)
    first_box = create(:box, league:, name: "Box 1")
    second_box = create(:box, league:, name: "Box 2")
    user = create(:player)
    create(:membership, box: first_box, player: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}

    expect { post box_memberships_path(second_box) }.not_to change(Membership, :count)
    expect(flash[:alert]).to include(I18n.t("activerecord.errors.models.membership.already_in_league_box"))
  end
end
