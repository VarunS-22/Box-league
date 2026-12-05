require "rails_helper"

RSpec.describe "Box matches", type: :request do
  it "new accepts a permitted new-record request" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get new_box_match_path(parent_record)
    expect(response).to have_http_status(:ok)
  end

  it "new prevents a guest from accessing protected records" do
    parent_record = create(:box)
    get new_box_match_path(parent_record)
    expect(response).to redirect_to("/login")
  end

  it "create persists the submitted values" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    # Both players must belong to the box (Match#players_in_box).
    box_players = create_list(:membership, 2, box: parent_record).map(&:player)
    submitted_values = {player_one_id: box_players.first.id, player_two_id: box_players.last.id, scheduled_at: Time.utc(2000, 1, 1)}
    other_parent = create(:box)
    existing_ids = Match.pluck(:id)
    expect {
      post box_matches_path(parent_record), params: {match: submitted_values.merge(box_id: other_parent.id)}
    }.to change(Match, :count).by(1)
    record = Match.where.not(id: existing_ids).sole
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(record).to have_attributes(**submitted_values)
    expect(record.box_id).to eq(parent_record.id)
  end

  it "create rejects a missing player_one without persisting changes" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {player_one_id: nil, player_two_id: create(:player).id, scheduled_at: Time.utc(2000, 1, 1)}
    expect {
      post box_matches_path(parent_record), params: {match: submitted_values}
    }.not_to change(Match, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:box)
    submitted_values = {player_one_id: create(:player).id, player_two_id: create(:player).id, scheduled_at: Time.utc(2000, 1, 1)}
    expect {
      post box_matches_path(parent_record), params: {match: submitted_values}
    }.not_to change(Match, :count)
    expect(response).to redirect_to("/login")
  end

  it "new_player_one_options lists the players whose name contains the search, ignoring case" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    # The options list only the box's players (Match#players_in_box).
    matching = create(:player, name: "name_updated")
    create(:membership, box: parent_record, player: matching)
    create(:membership, box: parent_record, player: create(:player, name: "name"))
    get new_box_match_player_one_options_path(parent_record), params: {q: matching.name.upcase}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq([{"label" => matching.name, "value" => matching.id}])
  end

  it "new_player_one_options lists at most 20 players" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    create_list(:player, 21).each { |player| create(:membership, box: parent_record, player:) }
    get new_box_match_player_one_options_path(parent_record), params: {q: ""}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.length).to eq(20)
  end

  it "new_player_one_options matches % and _ in the search literally" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    create(:player, name: "name_updated")
    get new_box_match_player_one_options_path(parent_record), params: {q: "%_"}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq([])
  end

  it "new_player_one_options ignores a NUL byte in the search" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    matching = create(:player, name: "name_updated")
    create(:membership, box: parent_record, player: matching)
    get new_box_match_player_one_options_path(parent_record), params: {q: "#{matching.name}\u0000"}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.pluck("value")).to include(matching.id)
  end

  it "new_player_one_options refuses a signed-out request" do
    parent_record = create(:box)
    get new_box_match_player_one_options_path(parent_record), params: {q: ""}
    expect(response).to have_http_status(:forbidden)
  end

  it "new_player_two_options lists the players whose name contains the search, ignoring case" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    # The options list only the box's players (Match#players_in_box).
    matching = create(:player, name: "name_updated")
    create(:membership, box: parent_record, player: matching)
    create(:membership, box: parent_record, player: create(:player, name: "name"))
    get new_box_match_player_two_options_path(parent_record), params: {q: matching.name.upcase}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq([{"label" => matching.name, "value" => matching.id}])
  end

  it "new_player_two_options lists at most 20 players" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    create_list(:player, 21).each { |player| create(:membership, box: parent_record, player:) }
    get new_box_match_player_two_options_path(parent_record), params: {q: ""}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.length).to eq(20)
  end

  it "new_player_two_options matches % and _ in the search literally" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    create(:player, name: "name_updated")
    get new_box_match_player_two_options_path(parent_record), params: {q: "%_"}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq([])
  end

  it "new_player_two_options ignores a NUL byte in the search" do
    user = create(:player)
    user.update!(organiser: true)
    parent_record = create(:box)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    matching = create(:player, name: "name_updated")
    create(:membership, box: parent_record, player: matching)
    get new_box_match_player_two_options_path(parent_record), params: {q: "#{matching.name}\u0000"}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.pluck("value")).to include(matching.id)
  end

  it "new_player_two_options refuses a signed-out request" do
    parent_record = create(:box)
    get new_box_match_player_two_options_path(parent_record), params: {q: ""}
    expect(response).to have_http_status(:forbidden)
  end

  it "offers only the box's players when an organiser adds a match" do
    organiser = create(:player)
    organiser.update!(organiser: true)
    box = create(:box)
    member = create(:player, name: "Member")
    create(:membership, box:, player: member)
    create(:player, name: "Outsider")
    post "/login", params: {email: organiser.email, password: "a sufficiently long password"}

    get new_box_match_player_one_options_path(box), params: {q: ""}

    expect(response.parsed_body.pluck("label")).to eq(["Member"])
  end
end
