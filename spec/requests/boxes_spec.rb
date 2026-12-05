require "rails_helper"

RSpec.describe "Box", type: :request do
  include ActionView::RecordIdentifier

  it "show shows the requested record" do
    user = create(:player)
    record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get box_path(record)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record))
  end

  it "show prevents a guest from accessing protected records" do
    record = create(:box)
    get box_path(record)
    expect(response).to redirect_to("/login")
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(box_path(record))
  end

  it "edit accepts a permitted edit request" do
    user = create(:player)
    user.update!(organiser: true)
    record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_box_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "edit prevents a guest from accessing protected records" do
    record = create(:box)
    get edit_box_path(record)
    expect(response).to redirect_to("/login")
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(edit_box_path(record))
  end

  it "update persists the submitted changes" do
    user = create(:player)
    user.update!(organiser: true)
    record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name_updated"
    expect(record.name).not_to eq(name_value)
    patch box_path(record), params: {box: {name: name_value}}
    record.reload
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(record.name).to eq(name_value)
  end

  it "update rejects a missing name without persisting changes" do
    user = create(:player)
    user.update!(organiser: true)
    record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    original_attributes = record.attributes
    patch box_path(record), params: {box: {name: nil}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "update prevents a guest from accessing protected records" do
    record = create(:box)
    name_value = "name_updated"
    original_attributes = record.attributes
    patch box_path(record), params: {box: {name: name_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to redirect_to("/login")
  end

  it "destroy removes the requested record" do
    user = create(:player)
    user.update!(organiser: true)
    record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete box_path(record)
    }.to change { Box.exists?(record.id) }.from(true).to(false)
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "destroy prevents a guest from accessing protected records" do
    record = create(:box)
    expect {
      delete box_path(record)
    }.not_to change { Box.exists?(record.id) }
    expect(response).to redirect_to("/login")
  end
end
