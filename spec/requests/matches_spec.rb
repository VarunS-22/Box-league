require "rails_helper"

RSpec.describe "Match", type: :request do
  include ActionView::RecordIdentifier

  it "index lists accessible records" do
    user = create(:player)
    record = create(:match)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get matches_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.box.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record, :list))
  end

  it "index prevents a guest from accessing protected records" do
    get matches_path
    expect(response).to redirect_to("/login")
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(matches_path)
  end

  it "denies a JSON request without HTML content" do
    get matches_path, as: :json

    expect(response).to have_http_status(:forbidden)
    expect(response.media_type).to eq("application/json")
    expect(response.body).to be_empty
  end

  it "show shows the requested record" do
    user = create(:player)
    record = create(:match)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get match_path(record)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.box.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record))
  end

  it "show prevents a guest from accessing protected records" do
    record = create(:match)
    get match_path(record)
    expect(response).to redirect_to("/login")
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(match_path(record))
  end

  it "edit accepts a permitted edit request" do
    user = create(:player)
    record = create(:match, player_one: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_match_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "edit prevents a guest from accessing protected records" do
    user = create(:player)
    record = create(:match, player_one: user)
    get edit_match_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(edit_match_path(record))
  end

  it "edit prevents another account from accessing protected records" do
    owner = create(:player)
    record = create(:match, player_one: owner)
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_match_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "update persists the submitted changes" do
    user = create(:player)
    record = create(:match, player_one: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    scheduled_at_value = Time.utc(2001, 1, 1)
    game_1_player_one_value = 2
    game_1_player_two_value = 2
    game_2_player_one_value = 2
    game_2_player_two_value = 2
    game_3_player_one_value = 2
    game_3_player_two_value = 2
    game_4_player_one_value = 2
    game_4_player_two_value = 2
    game_5_player_one_value = 2
    game_5_player_two_value = 2
    expect(record.scheduled_at).not_to eq(scheduled_at_value)
    patch match_path(record), params: {match: {scheduled_at: scheduled_at_value, game_1_player_one: game_1_player_one_value, game_1_player_two: game_1_player_two_value, game_2_player_one: game_2_player_one_value, game_2_player_two: game_2_player_two_value, game_3_player_one: game_3_player_one_value, game_3_player_two: game_3_player_two_value, game_4_player_one: game_4_player_one_value, game_4_player_two: game_4_player_two_value, game_5_player_one: game_5_player_one_value, game_5_player_two: game_5_player_two_value}}
    record.reload
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(record.scheduled_at).to eq(scheduled_at_value)
    expect(record.game_1_player_one).to eq(game_1_player_one_value)
    expect(record.game_1_player_two).to eq(game_1_player_two_value)
    expect(record.game_2_player_one).to eq(game_2_player_one_value)
    expect(record.game_2_player_two).to eq(game_2_player_two_value)
    expect(record.game_3_player_one).to eq(game_3_player_one_value)
    expect(record.game_3_player_two).to eq(game_3_player_two_value)
    expect(record.game_4_player_one).to eq(game_4_player_one_value)
    expect(record.game_4_player_two).to eq(game_4_player_two_value)
    expect(record.game_5_player_one).to eq(game_5_player_one_value)
    expect(record.game_5_player_two).to eq(game_5_player_two_value)
  end

  it "update prevents a guest from accessing protected records" do
    user = create(:player)
    record = create(:match, player_one: user)
    scheduled_at_value = Time.utc(2001, 1, 1)
    game_1_player_one_value = 2
    game_1_player_two_value = 2
    game_2_player_one_value = 2
    game_2_player_two_value = 2
    game_3_player_one_value = 2
    game_3_player_two_value = 2
    game_4_player_one_value = 2
    game_4_player_two_value = 2
    game_5_player_one_value = 2
    game_5_player_two_value = 2
    original_attributes = record.attributes
    patch match_path(record), params: {match: {scheduled_at: scheduled_at_value, game_1_player_one: game_1_player_one_value, game_1_player_two: game_1_player_two_value, game_2_player_one: game_2_player_one_value, game_2_player_two: game_2_player_two_value, game_3_player_one: game_3_player_one_value, game_3_player_two: game_3_player_two_value, game_4_player_one: game_4_player_one_value, game_4_player_two: game_4_player_two_value, game_5_player_one: game_5_player_one_value, game_5_player_two: game_5_player_two_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to redirect_to("/login")
  end

  it "update prevents another account from accessing protected records" do
    owner = create(:player)
    record = create(:match, player_one: owner)
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    scheduled_at_value = Time.utc(2001, 1, 1)
    game_1_player_one_value = 2
    game_1_player_two_value = 2
    game_2_player_one_value = 2
    game_2_player_two_value = 2
    game_3_player_one_value = 2
    game_3_player_two_value = 2
    game_4_player_one_value = 2
    game_4_player_two_value = 2
    game_5_player_one_value = 2
    game_5_player_two_value = 2
    original_attributes = record.attributes
    patch match_path(record), params: {match: {scheduled_at: scheduled_at_value, game_1_player_one: game_1_player_one_value, game_1_player_two: game_1_player_two_value, game_2_player_one: game_2_player_one_value, game_2_player_two: game_2_player_two_value, game_3_player_one: game_3_player_one_value, game_3_player_two: game_3_player_two_value, game_4_player_one: game_4_player_one_value, game_4_player_two: game_4_player_two_value, game_5_player_one: game_5_player_one_value, game_5_player_two: game_5_player_two_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:not_found)
  end

  it "cancel moves status from scheduled to cancelled" do
    user = create(:player)
    record = create(:match, player_one: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    patch cancel_match_path(record)
    expect(response).to redirect_to(match_path(record))
    expect(flash[:success]).to be_present
    expect(record.reload.status).to eq("cancelled")
  end

  it "cancel refuses another account" do
    owner = create(:player)
    record = create(:match, player_one: owner)
    user = create(:player)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    patch cancel_match_path(record)
    expect(response).to have_http_status(:forbidden)
    expect(response.media_type).to eq("text/html")
    expect(response.body).to be_present
    expect(record.reload.status).to eq("scheduled")
  end

  it "cancel sends a guest to sign in" do
    owner = create(:player)
    record = create(:match, player_one: owner)
    patch cancel_match_path(record)
    expect(response).to redirect_to("/login")
    expect(record.reload.status).to eq("scheduled")
  end
end
