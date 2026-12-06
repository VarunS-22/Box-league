require "rails_helper"

RSpec.describe "Box players", type: :request do
  let(:league) { create(:league, starts_on: Date.current - 10, ends_on: Date.current + 30) }
  let(:box) { create(:box, league:, name: "Box 1") }
  let(:demo) { join(create(:player, name: "Demo")) }
  let(:ben) { join(create(:player, name: "Ben")) }
  # A free time two days from now, 18:00–20:00 club time.
  let(:evening) { 2.days.from_now.change(hour: 18) }

  def join(player, into: box)
    create(:membership, box: into, player:)
    player
  end

  def sign_in(player)
    post "/login", params: {email: player.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
  end

  before { create(:availability, player: ben, starts_at: evening, ends_at: evening + 2.hours) }

  describe "GET /boxes/:box_id/players/:id" do
    it "shows a box mate's free times with start times to book, and their upcoming matches" do
      sam = join(create(:player, name: "Sam"))
      create(:match, box:, player_one: ben, player_two: sam, scheduled_at: evening + 1.day)
      sign_in(demo)

      get box_player_path(box, ben)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(ERB::Util.h(I18n.t("boxes.players.show.free_times", name: "Ben")))
      expect(response.body).to include(%(value="#{evening.iso8601}"))
      expect(response.body).to include(I18n.t("boxes.players.show.book"))
      expect(response.body).to include("Sam")
    end

    it "shows the pair's match instead of start times once they have one" do
      create(:match, box:, player_one: demo, player_two: ben, scheduled_at: evening + 30.minutes)
      sign_in(demo)

      get box_player_path(box, ben)

      expect(response.body).to include(I18n.t("boxes.players.show.your_match", name: "Ben"))
      expect(response.body).not_to include(I18n.t("boxes.players.show.book"))
    end

    it "shows an organiser outside the box the page without booking" do
      sign_in(create(:player, organiser: true))

      get box_player_path(box, ben)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(ERB::Util.h(I18n.t("boxes.players.show.free_times", name: "Ben")))
      expect(response.body).not_to include(I18n.t("boxes.players.show.book"))
    end

    it "refuses a player from another box" do
      sign_in(join(create(:player), into: create(:box, league:)))

      get box_player_path(box, ben)

      expect(response).to have_http_status(:forbidden)
      expect(response.body).not_to include(ERB::Util.h(I18n.t("boxes.players.show.free_times", name: "Ben")))
    end

    it "is not found for a player who isn't in the box" do
      sign_in(demo)
      get box_player_path(box, create(:player))
      expect(response).to have_http_status(:not_found)
    end

    it "sends a guest to sign in" do
      get box_player_path(box, ben)
      expect(response).to redirect_to("/login")
    end
  end

  describe "POST /boxes/:box_id/players/:id/book" do
    it "books the match and opens it" do
      sign_in(demo)

      expect { post book_box_player_path(box, ben), params: {starts_at: (evening + 15.minutes).iso8601} }
        .to change(Match, :count).by(1)

      match = Match.last
      expect(match).to have_attributes(box:, player_one: demo, player_two: ben, scheduled_at: evening + 15.minutes)
      expect(response).to redirect_to(match_path(match))
      expect(flash[:success]).to eq(I18n.t("boxes.players.book.success", opponent: "Ben", time: I18n.l(match.scheduled_at, format: :match)))
    end

    it "explains a time outside the box mate's free time and books nothing" do
      sign_in(demo)

      expect { post book_box_player_path(box, ben), params: {starts_at: (evening + 90.minutes).iso8601} }
        .not_to change(Match, :count)

      expect(response).to redirect_to(box_player_path(box, ben))
      expect(flash[:alert]).to eq(I18n.t("boxes.players.book.not_free", opponent: "Ben"))
    end

    it "explains a missing or unreadable time" do
      sign_in(demo)

      post book_box_player_path(box, ben), params: {starts_at: "soon"}

      expect(flash[:alert]).to eq(I18n.t("boxes.players.book.no_time", opponent: "Ben"))
    end

    it "refuses a pair that already has a match" do
      create(:match, box:, player_one: ben, player_two: demo, scheduled_at: nil)
      sign_in(demo)

      expect { post book_box_player_path(box, ben), params: {starts_at: evening.iso8601} }.not_to change(Match, :count)

      expect(flash[:alert]).to eq(I18n.t("boxes.players.book.already_matched", opponent: "Ben"))
    end

    it "refuses a player from another box, an organiser outside the box, and booking yourself" do
      [join(create(:player), into: create(:box, league:)), create(:player, organiser: true)].each do |account|
        sign_in(account)
        expect { post book_box_player_path(box, ben), params: {starts_at: evening.iso8601} }.not_to change(Match, :count)
        expect(response).to have_http_status(:forbidden)
        post "/logout"
      end

      sign_in(ben)
      post book_box_player_path(box, ben), params: {starts_at: evening.iso8601}
      expect(response).to have_http_status(:forbidden)
    end

    it "refuses booking once the league has ended" do
      league.update!(starts_on: Date.current - 60, ends_on: Date.current - 1)
      sign_in(demo)

      expect { post book_box_player_path(box, ben), params: {starts_at: evening.iso8601} }.not_to change(Match, :count)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "links to box player pages" do
    it "links each player on the box page and in the standings for players in the box" do
      sign_in(demo)

      get box_path(box)
      expect(response.body).to include(box_player_path(box, ben))

      get standings_path(box_id: box.id)
      expect(response.body).to include(box_player_path(box, ben))
    end

    it "does not link them for a player from another box" do
      sign_in(join(create(:player), into: create(:box, league:)))

      get box_path(box)
      expect(response.body).to include("Ben")
      expect(response.body).not_to include(box_player_path(box, ben))
    end
  end
end
