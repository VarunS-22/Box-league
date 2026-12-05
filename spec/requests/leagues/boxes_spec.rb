require "rails_helper"

RSpec.describe "League boxes", type: :request do
  it "new accepts a permitted new-record request" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:league)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get new_league_box_path(parent_record)
    expect(response).to have_http_status(:ok)
  end

  it "new prevents a guest from accessing protected records" do
    parent_record = create(:league)
    get new_league_box_path(parent_record)
    expect(response).to redirect_to("/login")
  end

  it "create persists the submitted values" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:league)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {name: "name"}
    other_parent = create(:league)
    existing_ids = Box.pluck(:id)
    expect {
      post league_boxes_path(parent_record), params: {box: submitted_values.merge(league_id: other_parent.id)}
    }.to change(Box, :count).by(1)
    record = Box.where.not(id: existing_ids).sole
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(record).to have_attributes(**submitted_values)
    expect(record.league_id).to eq(parent_record.id)
  end

  it "create rejects a missing name without persisting changes" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:league)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {name: nil}
    expect {
      post league_boxes_path(parent_record), params: {box: submitted_values}
    }.not_to change(Box, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:league)
    submitted_values = {name: "name"}
    expect {
      post league_boxes_path(parent_record), params: {box: submitted_values}
    }.not_to change(Box, :count)
    expect(response).to redirect_to("/login")
  end
end
