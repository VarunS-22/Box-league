require "rails_helper"

RSpec.describe "League", type: :request do
  include ActionView::RecordIdentifier

  it "index lists accessible records" do
    user = create(:player)
    record = create(:league)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get leagues_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record, :list))
  end

  it "index prevents a guest from accessing protected records" do
    get leagues_path
    expect(response).to redirect_to("/login")
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(leagues_path)
  end

  it "denies a JSON request without HTML content" do
    get leagues_path, as: :json

    expect(response).to have_http_status(:forbidden)
    expect(response.media_type).to eq("application/json")
    expect(response.body).to be_empty
  end

  it "show shows the requested record" do
    user = create(:player)
    record = create(:league)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get league_path(record)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record))
  end

  it "show prevents a guest from accessing protected records" do
    record = create(:league)
    get league_path(record)
    expect(response).to redirect_to("/login")
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(league_path(record))
  end

  it "new accepts a permitted new-record request" do
    user = create(:player)
    user.update!(organiser: true)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get new_league_path
    expect(response).to have_http_status(:ok)
  end

  it "new prevents a guest from accessing protected records" do
    get new_league_path
    expect(response).to redirect_to("/login")
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(new_league_path)
  end

  it "create persists the submitted values" do
    user = create(:player)
    user.update!(organiser: true)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name"
    starts_on_value = Date.new(2000, 1, 1, Date::GREGORIAN)
    ends_on_value = Date.new(2000, 1, 1, Date::GREGORIAN)
    match_format_value = "best_of_5"
    existing_ids = League.pluck(:id)
    expect {
      post leagues_path, params: {league: {name: name_value, starts_on: starts_on_value, ends_on: ends_on_value, match_format: match_format_value}}
    }.to change(League, :count).by(1)
    record = League.where.not(id: existing_ids).sole
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(record.name).to eq(name_value)
    expect(record.starts_on).to eq(starts_on_value)
    expect(record.ends_on).to eq(ends_on_value)
    expect(record.match_format).to eq(match_format_value)
  end

  it "create rejects a missing name without persisting changes" do
    user = create(:player)
    user.update!(organiser: true)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    starts_on_value = Date.new(2000, 1, 1, Date::GREGORIAN)
    ends_on_value = Date.new(2000, 1, 1, Date::GREGORIAN)
    match_format_value = "best_of_5"
    expect {
      post leagues_path, params: {league: {starts_on: starts_on_value, ends_on: ends_on_value, match_format: match_format_value, name: nil}}
    }.not_to change(League, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "create prevents a guest from accessing protected records" do
    name_value = "name"
    starts_on_value = Date.new(2000, 1, 1, Date::GREGORIAN)
    ends_on_value = Date.new(2000, 1, 1, Date::GREGORIAN)
    match_format_value = "best_of_5"
    expect {
      post leagues_path, params: {league: {name: name_value, starts_on: starts_on_value, ends_on: ends_on_value, match_format: match_format_value}}
    }.not_to change(League, :count)
    expect(response).to redirect_to("/login")
  end

  it "edit accepts a permitted edit request" do
    user = create(:player)
    user.update!(organiser: true)
    record = create(:league)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_league_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "edit prevents a guest from accessing protected records" do
    record = create(:league)
    get edit_league_path(record)
    expect(response).to redirect_to("/login")
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(edit_league_path(record))
  end

  it "update persists the submitted changes" do
    user = create(:player)
    user.update!(organiser: true)
    record = create(:league)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name_updated"
    starts_on_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    ends_on_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    match_format_value = "best_of_3"
    expect(record.name).not_to eq(name_value)
    patch league_path(record), params: {league: {name: name_value, starts_on: starts_on_value, ends_on: ends_on_value, match_format: match_format_value}}
    record.reload
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(record.name).to eq(name_value)
    expect(record.starts_on).to eq(starts_on_value)
    expect(record.ends_on).to eq(ends_on_value)
    expect(record.match_format).to eq(match_format_value)
  end

  it "update rejects a missing name without persisting changes" do
    user = create(:player)
    user.update!(organiser: true)
    record = create(:league)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    starts_on_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    ends_on_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    match_format_value = "best_of_3"
    original_attributes = record.attributes
    patch league_path(record), params: {league: {starts_on: starts_on_value, ends_on: ends_on_value, match_format: match_format_value, name: nil}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "update prevents a guest from accessing protected records" do
    record = create(:league)
    name_value = "name_updated"
    starts_on_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    ends_on_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    match_format_value = "best_of_3"
    original_attributes = record.attributes
    patch league_path(record), params: {league: {name: name_value, starts_on: starts_on_value, ends_on: ends_on_value, match_format: match_format_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to redirect_to("/login")
  end

  it "destroy removes the requested record" do
    user = create(:player)
    user.update!(organiser: true)
    record = create(:league)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete league_path(record)
    }.to change { League.exists?(record.id) }.from(true).to(false)
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "destroy prevents a guest from accessing protected records" do
    record = create(:league)
    expect {
      delete league_path(record)
    }.not_to change { League.exists?(record.id) }
    expect(response).to redirect_to("/login")
  end

  context "index query growth", :n_plus_one do
    let!(:user) do
      user = create(:player)
      user
    end

    before do
      post "/login", params: {email: user.email, password: "a sufficiently long password"}
      expect(response).to have_http_status(:redirect)
    end

    populate do |n|
      @dom_ids = []
      @descriptors = Array.new(n) do
        record = create(:league)
        @dom_ids << dom_id(record, :list)
        record.name
      end
    end

    warmup { get leagues_path }

    it "keeps query count stable as the list grows" do
      expect {
        get leagues_path

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body.text).to include(*@descriptors)
        expect(response.parsed_body.css("[id]").pluck("id")).to include(*@dom_ids)
      }.to perform_constant_number_of_queries.with_scale_factors(2, 5)
    end
  end
end
