require "rails_helper"

RSpec.describe "Standings", type: :request do
  def sign_in(player)
    post "/login", params: {email: player.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
  end

  it "shows the signed-in player's box by default" do
    league = create(:league, starts_on: Date.current - 10, ends_on: Date.current + 30, name: "Winter")
    box = create(:box, league:, name: "Box 1")
    other_box = create(:box, league:, name: "Box 2")
    player = create(:player, name: "Demo")
    create(:membership, box:, player:)
    create(:membership, box: other_box, player: create(:player, name: "Jordan"))

    sign_in(player)
    get standings_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Demo (you)")
    expect(response.body).not_to include("Jordan")
  end

  it "shows another box chosen from the menu" do
    league = create(:league, starts_on: Date.current - 10, ends_on: Date.current + 30)
    other_box = create(:box, league:, name: "Box 2")
    create(:membership, box: other_box, player: create(:player, name: "Jordan"))
    sign_in(create(:player))

    get standings_path(box_id: other_box.id)

    expect(response.body).to include("Jordan")
  end

  it "says when there are no boxes yet" do
    sign_in(create(:player))
    get standings_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(I18n.t("standings.empty.none"))
  end

  it "sends a guest to sign in" do
    get standings_path
    expect(response).to redirect_to("/login")
  end
end
