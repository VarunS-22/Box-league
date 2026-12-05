require "rails_helper"

RSpec.describe "Availability", type: :request do
  include ActionView::RecordIdentifier

  it "index lists accessible records" do
    user = create(:player)
    record = create(:availability, player: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get availabilities_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record, :list))
  end

  it "index prevents a guest from accessing protected records" do
    get availabilities_path
    expect(response).to redirect_to("/login")
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(availabilities_path)
  end

  it "index prevents another account from accessing protected records" do
    owner = create(:player)
    record = create(:availability, player: owner)
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get availabilities_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.css("[id]").pluck("id")).not_to include(dom_id(record, :list))
  end

  it "show shows the requested record" do
    user = create(:player)
    record = create(:availability, player: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get availability_path(record)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record))
  end

  it "show prevents a guest from accessing protected records" do
    user = create(:player)
    record = create(:availability, player: user)
    get availability_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(availability_path(record))
  end

  it "show prevents another account from accessing protected records" do
    owner = create(:player)
    record = create(:availability, player: owner)
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get availability_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "new accepts a permitted new-record request" do
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get new_availability_path
    expect(response).to have_http_status(:ok)
  end

  it "new prevents a guest from accessing protected records" do
    get new_availability_path
    expect(response).to redirect_to("/login")
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(new_availability_path)
  end

  it "create persists the submitted values" do
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    starts_at_value = Time.utc(2000, 1, 1)
    ends_at_value = Time.utc(2000, 1, 2)
    existing_ids = Availability.pluck(:id)
    expect {
      post availabilities_path, params: {availability: {starts_at: starts_at_value, ends_at: ends_at_value}}
    }.to change(Availability, :count).by(1)
    record = Availability.where.not(id: existing_ids).sole
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(record.starts_at).to eq(starts_at_value)
    expect(record.ends_at).to eq(ends_at_value)
  end

  it "create rejects a missing starts_at without persisting changes" do
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    ends_at_value = Time.utc(2000, 1, 1)
    expect {
      post availabilities_path, params: {availability: {ends_at: ends_at_value, starts_at: nil}}
    }.not_to change(Availability, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "create prevents a guest from accessing protected records" do
    starts_at_value = Time.utc(2000, 1, 1)
    ends_at_value = Time.utc(2000, 1, 2)
    expect {
      post availabilities_path, params: {availability: {starts_at: starts_at_value, ends_at: ends_at_value}}
    }.not_to change(Availability, :count)
    expect(response).to redirect_to("/login")
  end

  it "edit accepts a permitted edit request" do
    user = create(:player)
    record = create(:availability, player: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_availability_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "edit prevents a guest from accessing protected records" do
    user = create(:player)
    record = create(:availability, player: user)
    get edit_availability_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(edit_availability_path(record))
  end

  it "edit prevents another account from accessing protected records" do
    owner = create(:player)
    record = create(:availability, player: owner)
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_availability_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "update persists the submitted changes" do
    user = create(:player)
    record = create(:availability, player: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    starts_at_value = Time.utc(2001, 1, 1)
    ends_at_value = Time.utc(2001, 1, 2)
    expect(record.starts_at).not_to eq(starts_at_value)
    patch availability_path(record), params: {availability: {starts_at: starts_at_value, ends_at: ends_at_value}}
    record.reload
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(record.starts_at).to eq(starts_at_value)
    expect(record.ends_at).to eq(ends_at_value)
  end

  it "update rejects a missing starts_at without persisting changes" do
    user = create(:player)
    record = create(:availability, player: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    ends_at_value = Time.utc(2001, 1, 1)
    original_attributes = record.attributes
    patch availability_path(record), params: {availability: {ends_at: ends_at_value, starts_at: nil}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "update prevents a guest from accessing protected records" do
    user = create(:player)
    record = create(:availability, player: user)
    starts_at_value = Time.utc(2001, 1, 1)
    ends_at_value = Time.utc(2001, 1, 2)
    original_attributes = record.attributes
    patch availability_path(record), params: {availability: {starts_at: starts_at_value, ends_at: ends_at_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to redirect_to("/login")
  end

  it "update prevents another account from accessing protected records" do
    owner = create(:player)
    record = create(:availability, player: owner)
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    starts_at_value = Time.utc(2001, 1, 1)
    ends_at_value = Time.utc(2001, 1, 2)
    original_attributes = record.attributes
    patch availability_path(record), params: {availability: {starts_at: starts_at_value, ends_at: ends_at_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:not_found)
  end

  it "destroy removes the requested record" do
    user = create(:player)
    record = create(:availability, player: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete availability_path(record)
    }.to change { Availability.exists?(record.id) }.from(true).to(false)
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "destroy prevents a guest from accessing protected records" do
    user = create(:player)
    record = create(:availability, player: user)
    expect {
      delete availability_path(record)
    }.not_to change { Availability.exists?(record.id) }
    expect(response).to redirect_to("/login")
  end

  it "destroy prevents another account from accessing protected records" do
    owner = create(:player)
    record = create(:availability, player: owner)
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete availability_path(record)
    }.not_to change { Availability.exists?(record.id) }
    expect(response).to have_http_status(:not_found)
  end

  it "create books a match when the free time overlaps a box-mate's by 45 minutes" do
    league = create(:league, starts_on: Date.current, ends_on: Date.current + 30)
    box = create(:box, league:)
    user = create(:player)
    box_mate = create(:player)
    [user, box_mate].each { |player| create(:membership, box:, player:) }
    from = 2.days.from_now.change(hour: 18)
    create(:availability, player: box_mate, starts_at: from + 30.minutes, ends_at: from + 3.hours)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}

    expect {
      post availabilities_path, params: {availability: {starts_at: from, ends_at: from + 2.hours}}
    }.to change(Match, :count).by(1)
    expect(Match.sole).to have_attributes(scheduled_at: from + 30.minutes, box:)
    expect(flash[:success]).to include(I18n.t("availabilities.booked", count: 1))
  end
end
