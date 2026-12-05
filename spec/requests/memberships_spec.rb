require "rails_helper"

RSpec.describe "Membership", type: :request do
  it "destroy removes the requested record" do
    user = create(:player)
    record = create(:membership, player: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expected_destination = box_path(record.box_id)
    expect {
      delete membership_path(record)
    }.to change { Membership.exists?(record.id) }.from(true).to(false)
    expect(response).to redirect_to(expected_destination)
  end

  it "destroy prevents a guest from accessing protected records" do
    user = create(:player)
    record = create(:membership, player: user)
    expect {
      delete membership_path(record)
    }.not_to change { Membership.exists?(record.id) }
    expect(response).to redirect_to("/login")
  end

  it "destroy prevents another account from accessing protected records" do
    owner = create(:player)
    record = create(:membership, player: owner)
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete membership_path(record)
    }.not_to change { Membership.exists?(record.id) }
    expect(response).to have_http_status(:not_found)
  end
end
