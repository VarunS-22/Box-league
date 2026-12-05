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
    # A valid squash score (match.squash_score): 2-2 is not a finished game, so the values are a real
    # best-of-5 result that ends 3-2.
    game_1_player_one_value = 11
    game_1_player_two_value = 7
    game_2_player_one_value = 9
    game_2_player_two_value = 11
    game_3_player_one_value = 12
    game_3_player_two_value = 10
    game_4_player_one_value = 8
    game_4_player_two_value = 11
    game_5_player_one_value = 14
    game_5_player_two_value = 12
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
    # A valid squash score (match.squash_score): 2-2 is not a finished game, so the values are a real
    # best-of-5 result that ends 3-2.
    game_1_player_one_value = 11
    game_1_player_two_value = 7
    game_2_player_one_value = 9
    game_2_player_two_value = 11
    game_3_player_one_value = 12
    game_3_player_two_value = 10
    game_4_player_one_value = 8
    game_4_player_two_value = 11
    game_5_player_one_value = 14
    game_5_player_two_value = 12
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
    # A valid squash score (match.squash_score): 2-2 is not a finished game, so the values are a real
    # best-of-5 result that ends 3-2.
    game_1_player_one_value = 11
    game_1_player_two_value = 7
    game_2_player_one_value = 9
    game_2_player_two_value = 11
    game_3_player_one_value = 12
    game_3_player_two_value = 10
    game_4_player_one_value = 8
    game_4_player_two_value = 11
    game_5_player_one_value = 14
    game_5_player_two_value = 12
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

  def sign_in(player)
    post "/login", params: {email: player.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
  end

  def awaiting_match
    match = create(:match, :with_finished_score)
    match.submit_score!(match.player_one)
    match
  end

  it "submit_score moves a finished score to awaiting confirmation and records who entered it" do
    match = create(:match, :with_finished_score)
    sign_in(match.player_two)
    patch submit_score_match_path(match)
    expect(response).to redirect_to(match_path(match))
    expect(flash[:success]).to be_present
    match.reload
    expect(match.status).to eq("awaiting_confirmation")
    expect(match.score_entered_by).to eq(match.player_two)
  end

  it "submit_score from the score form saves the games and submits them" do
    match = create(:match)
    sign_in(match.player_one)
    patch match_path(match), params: {submit_score: "1", match: {game_1_player_one: 11, game_1_player_two: 5, game_2_player_one: 11, game_2_player_two: 9, game_3_player_one: 14, game_3_player_two: 12}}
    expect(response).to redirect_to(match_path(match))
    match.reload
    expect(match).to be_awaiting_confirmation
    expect(match.winner).to eq(match.player_one)
  end

  it "submit_score refuses an unfinished match and says why" do
    match = create(:match, game_1_player_one: 11, game_1_player_two: 5)
    sign_in(match.player_one)
    patch match_path(match), params: {submit_score: "1", match: {game_2_player_one: 11, game_2_player_two: 9}}
    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("isn&#39;t a finished match yet")
    expect(match.reload).to be_scheduled
    expect(match.game_2_player_one).to eq(11)
  end

  it "submit_score refuses another account" do
    match = create(:match, :with_finished_score)
    sign_in(create(:player))
    patch submit_score_match_path(match)
    expect(response).to have_http_status(:forbidden)
    expect(match.reload).to be_scheduled
  end

  it "submit_score sends a guest to sign in" do
    match = create(:match, :with_finished_score)
    patch submit_score_match_path(match)
    expect(response).to redirect_to("/login")
    expect(match.reload).to be_scheduled
  end

  it "confirm_score moves status from awaiting_confirmation to played" do
    match = awaiting_match
    sign_in(match.player_two)
    patch confirm_score_match_path(match)
    expect(response).to redirect_to(match_path(match))
    expect(match.reload.status).to eq("played")
    expect(match.score_confirmed_at).to be_present
  end

  it "confirm_score refuses the player who entered the score and another account" do
    match = awaiting_match
    [match.player_one, create(:player)].each do |player|
      sign_in(player)
      patch confirm_score_match_path(match)
      expect(response).to have_http_status(:forbidden)
      post "/logout"
    end
    expect(match.reload.status).to eq("awaiting_confirmation")
  end

  it "confirm_score refuses status scheduled" do
    match = awaiting_match
    match.reject_score!
    sign_in(match.player_two)
    patch confirm_score_match_path(match)
    expect(response).to redirect_to(match_path(match))
    expect(flash[:alert]).to be_present
    expect(match.reload.status).to eq("scheduled")
  end

  it "confirm_score sends a guest to sign in" do
    match = awaiting_match
    patch confirm_score_match_path(match)
    expect(response).to redirect_to("/login")
    expect(match.reload.status).to eq("awaiting_confirmation")
  end

  it "reject_score moves status from awaiting_confirmation to scheduled" do
    match = awaiting_match
    sign_in(match.player_two)
    patch reject_score_match_path(match)
    expect(response).to redirect_to(match_path(match))
    match.reload
    expect(match.status).to eq("scheduled")
    expect(match.score_entered_at).to be_nil
  end

  it "reject_score refuses another account" do
    match = awaiting_match
    sign_in(create(:player))
    patch reject_score_match_path(match)
    expect(response).to have_http_status(:forbidden)
    expect(match.reload.status).to eq("awaiting_confirmation")
  end

  it "reject_score refuses status scheduled" do
    match = awaiting_match
    match.reject_score!
    sign_in(match.player_two)
    patch reject_score_match_path(match)
    expect(flash[:alert]).to be_present
    expect(match.reload.status).to eq("scheduled")
  end

  it "reject_score sends a guest to sign in" do
    match = awaiting_match
    patch reject_score_match_path(match)
    expect(response).to redirect_to("/login")
    expect(match.reload.status).to eq("awaiting_confirmation")
  end

  it "cancel refuses status awaiting_confirmation" do
    match = awaiting_match
    sign_in(match.player_one)
    patch cancel_match_path(match)
    expect(response).to have_http_status(:forbidden)
    expect(match.reload.status).to eq("awaiting_confirmation")
  end

  it "cancel lets the pair be matched again from free times" do
    match = create(:match, scheduled_at: nil)
    match.box.league.update!(starts_on: Date.current, ends_on: Date.current + 30)
    from = 2.days.from_now.change(hour: 18)
    [match.player_one, match.player_two].each { |player| create(:availability, player:, starts_at: from, ends_at: from + 2.hours) }
    sign_in(match.player_one)
    expect { patch cancel_match_path(match) }.to change(Match, :count).by(1)
    expect(Match.where.not(id: match.id).sole.scheduled_at).to eq(from)
  end

  it "reschedule offers times both players are free and saves the chosen one" do
    match = create(:match, scheduled_at: 2.days.from_now.change(hour: 18))
    match.box.league.update!(starts_on: Date.current, ends_on: Date.current + 30)
    later = 3.days.from_now.change(hour: 19)
    [match.player_one, match.player_two].each { |player| create(:availability, player:, starts_at: later, ends_at: later + 1.hour) }
    sign_in(match.player_one)

    get reschedule_match_path(match)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(later.iso8601)

    patch match_path(match), params: {suggested_at: later.iso8601, match: {scheduled_at: ""}}
    expect(response).to redirect_to(match_path(match))
    expect(match.reload.scheduled_at).to eq(later)
  end

  it "reschedule accepts another time and is refused to other accounts" do
    match = create(:match, scheduled_at: 2.days.from_now.change(hour: 18))
    sign_in(create(:player))
    get reschedule_match_path(match)
    expect(response).to have_http_status(:not_found)
    post "/logout"

    sign_in(match.player_two)
    patch match_path(match), params: {suggested_at: "other", match: {scheduled_at: "2026-12-20T10:00"}}
    expect(match.reload.scheduled_at).to eq(Time.zone.parse("2026-12-20 10:00"))
  end

  it "index lists upcoming matches soonest first and past matches most recent first, with scores" do
    box = create(:box)
    upcoming_later = create(:match, box:, scheduled_at: 3.days.from_now)
    upcoming_sooner = create(:match, box:, scheduled_at: 1.day.from_now)
    unscheduled = create(:match, box:, scheduled_at: nil)
    overdue = create(:match, box:, scheduled_at: 2.days.ago)
    played = create(:match, :with_finished_score, box:, scheduled_at: 5.days.ago)
    played.submit_score!(played.player_one)
    played.confirm_score!
    cancelled = create(:match, box:, scheduled_at: 1.day.ago)
    cancelled.cancel!
    sign_in(create(:player))

    get matches_path

    upcoming_ids = response.parsed_body.css("ul[aria-labelledby='upcoming-matches'] > li").pluck("id")
    past_ids = response.parsed_body.css("ul[aria-labelledby='past-matches'] > li").pluck("id")
    expect(upcoming_ids).to eq([upcoming_sooner, upcoming_later, unscheduled].map { |match| dom_id(match, :list) })
    expect(past_ids).to eq([cancelled, overdue, played].map { |match| dom_id(match, :list) })
    expect(response.parsed_body.text).to include("3–1 · 11–7, 9–11, 12–10, 11–8")
    expect(response.parsed_body.text).to include(I18n.t("matches.list_item.no_score"))
  end
end
