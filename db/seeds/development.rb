require "bigdecimal"
require "date"
require "time"

# Demo data for a club on Saturday 5 December 2026: a finished Sep–Oct league (best of 3) and the current
# Nov–Dec league (best of 5) with three boxes of five players. Sample times are club-local (config.time_zone,
# US Central). Every record is found or created, so running the seeds again adds nothing.

seed_player = lambda do |email, name, organiser: false|
  player = Player.find_or_initialize_by(email:)
  player.assign_attributes(name:, account_status: 2)
  player.organiser = true if organiser
  player.password = "password" if player.new_record? || !player.password?
  player.save!
  player
end

demo = seed_player.call("demo@example.com", "Demo Player", organiser: true)
alex = seed_player.call("alex@example.com", "Alex Morgan")
priya = seed_player.call("priya@example.com", "Priya Shah")
sam = seed_player.call("sam@example.com", "Sam Okafor")
ben = seed_player.call("ben@example.com", "Ben Carter")
jordan = seed_player.call("jordan@example.com", "Jordan Lee")
maria = seed_player.call("maria@example.com", "Maria Lopez")
tom = seed_player.call("tom@example.com", "Tom Becker")
keiko = seed_player.call("keiko@example.com", "Keiko Tanaka")
chloe = seed_player.call("chloe@example.com", "Chloe Dubois")
raj = seed_player.call("raj@example.com", "Raj Patel")
hannah = seed_player.call("hannah@example.com", "Hannah Kim")
luis = seed_player.call("luis@example.com", "Luis Romero")
fatima = seed_player.call("fatima@example.com", "Fatima Haddad")
owen = seed_player.call("owen@example.com", "Owen Price")

sep_oct_26 = League.find_or_create_by!(name: "Sep–Oct '26 Box League", starts_on: Date.iso8601("2026-09-01"), ends_on: Date.iso8601("2026-10-31"), match_format: "best_of_3")

nov_dec_26 = League.find_or_create_by!(name: "Nov–Dec '26 Box League", starts_on: Date.iso8601("2026-11-01"), ends_on: Date.iso8601("2026-12-31"))

box_1 = Box.find_or_create_by!(league: nov_dec_26, name: "Box 1")
box_2 = Box.find_or_create_by!(league: nov_dec_26, name: "Box 2")
box_3 = Box.find_or_create_by!(league: nov_dec_26, name: "Box 3")
old_box_1 = Box.find_or_create_by!(league: sep_oct_26, name: "Box 1")
old_box_2 = Box.find_or_create_by!(league: sep_oct_26, name: "Box 2")

{
  box_1 => [demo, alex, priya, sam, ben],
  box_2 => [jordan, maria, tom, keiko, chloe],
  box_3 => [raj, hannah, luis, fatima, owen],
  old_box_1 => [demo, alex, priya, sam],
  old_box_2 => [jordan, maria, tom, keiko]
}.each do |box, players|
  players.each { |player| Membership.find_or_create_by!(box:, player:) }
end

# Free times in the coming week. No two players in a box who still have to play each other have overlapping free
# times, so nothing is booked until someone changes their free times. To show auto-booking, sign in as Demo and add
# a free time on Wed 9 Dec from 18:30 to 20:00: it overlaps Ben's, and the app books Demo v Ben at 18:30.
[
  [demo, "2026-12-07T18:00:00", "2026-12-07T20:00:00"],
  [demo, "2026-12-10T19:00:00", "2026-12-10T21:00:00"],
  [alex, "2026-12-07T18:30:00", "2026-12-07T21:00:00"],
  [alex, "2026-12-10T19:00:00", "2026-12-10T20:30:00"],
  [priya, "2026-12-10T19:00:00", "2026-12-10T20:00:00"],
  [sam, "2026-12-13T10:00:00", "2026-12-13T12:00:00"],
  [ben, "2026-12-09T18:00:00", "2026-12-09T20:00:00"],
  [ben, "2026-12-12T09:00:00", "2026-12-12T11:00:00"],
  [maria, "2026-12-08T19:00:00", "2026-12-08T21:00:00"],
  [chloe, "2026-12-08T19:30:00", "2026-12-08T21:00:00"],
  [chloe, "2026-12-11T18:00:00", "2026-12-11T20:00:00"],
  [tom, "2026-12-11T17:30:00", "2026-12-11T19:30:00"],
  [raj, "2026-12-09T18:30:00", "2026-12-09T20:30:00"],
  [owen, "2026-12-09T19:00:00", "2026-12-09T21:00:00"],
  [hannah, "2026-12-12T09:30:00", "2026-12-12T12:00:00"],
  [owen, "2026-12-12T10:00:00", "2026-12-12T12:00:00"]
].each do |player, starts_at, ends_at|
  Availability.find_or_create_by!(player:, starts_at: Time.zone.parse(starts_at), ends_at: Time.zone.parse(ends_at))
end

seed_match = lambda do |box:, player_one:, player_two:, scheduled_at: nil|
  Match.find_or_create_by!(box:, player_one:, player_two:, scheduled_at: scheduled_at && Time.zone.parse(scheduled_at))
end

# Played and awaiting-confirmation samples: only submit_score! reaches these states, so they fire the events the
# way players do, then set entry and confirmation times shortly after the match.
seed_scored_match = lambda do |box:, player_one:, player_two:, scheduled_at:, games:, entered_by:, entered_at: nil, confirmed_at: nil, confirmed: true|
  match = seed_match.call(box:, player_one:, player_two:, scheduled_at:)
  if match.scheduled?
    games.each_with_index do |(one, two), index|
      match.public_send(:"game_#{index + 1}_player_one=", one)
      match.public_send(:"game_#{index + 1}_player_two=", two)
    end
    match.save!
    match.submit_score!(entered_by)
    match.confirm_score! if confirmed
    entered = entered_at ? Time.zone.parse(entered_at) : match.scheduled_at + 75.minutes
    confirmed_time = (confirmed_at ? Time.zone.parse(confirmed_at) : match.scheduled_at + 1.day) if confirmed
    match.update_columns(score_entered_at: entered, score_confirmed_at: confirmed_time)
  end
  match
end

seed_cancelled_match = lambda do |box:, player_one:, player_two:, scheduled_at:|
  match = seed_match.call(box:, player_one:, player_two:, scheduled_at:)
  match.cancel! if match.scheduled?
  match
end

# Sep–Oct '26 (best of 3, finished): every pair in both boxes played.
[
  [old_box_1, demo, alex, "2026-09-08T18:00:00", [[11, 8], [11, 6]]],
  [old_box_1, demo, priya, "2026-09-15T19:00:00", [[9, 11], [11, 7], [11, 9]]],
  [old_box_1, demo, sam, "2026-09-24T18:30:00", [[7, 11], [10, 12]]],
  [old_box_1, alex, priya, "2026-10-01T18:00:00", [[11, 5], [13, 11]]],
  [old_box_1, alex, sam, "2026-10-08T19:30:00", [[11, 9], [8, 11], [11, 4]]],
  [old_box_1, priya, sam, "2026-10-20T18:00:00", [[6, 11], [11, 8], [9, 11]]],
  [old_box_2, jordan, maria, "2026-09-10T18:00:00", [[11, 7], [11, 9]]],
  [old_box_2, jordan, tom, "2026-09-17T19:00:00", [[11, 13], [11, 6], [11, 8]]],
  [old_box_2, jordan, keiko, "2026-09-29T18:30:00", [[5, 11], [9, 11]]],
  [old_box_2, maria, tom, "2026-10-06T18:00:00", [[11, 3], [11, 7]]],
  [old_box_2, maria, keiko, "2026-10-13T19:00:00", [[11, 9], [12, 14], [8, 11]]],
  [old_box_2, tom, keiko, "2026-10-27T18:00:00", [[11, 8], [7, 11], [15, 13]]]
].each do |box, player_one, player_two, scheduled_at, games|
  seed_scored_match.call(box:, player_one:, player_two:, scheduled_at:, games:, entered_by: player_one)
end

# Nov–Dec '26, Box 1 (Demo's box). Demo has a match to play on Monday, a score from Priya to confirm, and Ben still
# to play.
seed_match.call(box: box_1, player_one: demo, player_two: alex, scheduled_at: "2026-12-07T18:30:00")

seed_scored_match.call(box: box_1, player_one: demo, player_two: sam, scheduled_at: "2026-11-12T19:00:00",
  games: [[11, 7], [9, 11], [12, 10], [11, 8]], entered_by: sam,
  entered_at: "2026-11-12T20:00:00", confirmed_at: "2026-11-13T08:30:00")

seed_scored_match.call(box: box_1, player_one: alex, player_two: priya, scheduled_at: "2026-11-18T18:00:00",
  games: [[11, 4], [11, 8], [11, 6]], entered_by: alex,
  entered_at: "2026-11-18T19:10:00", confirmed_at: "2026-11-19T12:00:00")

seed_scored_match.call(box: box_1, player_one: demo, player_two: priya, scheduled_at: "2026-11-26T19:00:00",
  games: [[8, 11], [11, 13], [11, 9], [6, 11]], entered_by: priya,
  entered_at: "2026-11-26T20:05:00", confirmed: false)

seed_scored_match.call(box: box_1, player_one: alex, player_two: sam, scheduled_at: "2026-11-20T18:30:00",
  games: [[11, 9], [8, 11], [11, 7], [10, 12], [9, 11]], entered_by: sam)

seed_scored_match.call(box: box_1, player_one: alex, player_two: ben, scheduled_at: "2026-11-24T19:00:00",
  games: [[11, 6], [11, 8], [5, 11], [11, 9]], entered_by: alex)

seed_scored_match.call(box: box_1, player_one: sam, player_two: ben, scheduled_at: "2026-11-30T18:00:00",
  games: [[7, 11], [9, 11], [10, 12]], entered_by: ben)

seed_cancelled_match.call(box: box_1, player_one: priya, player_two: ben, scheduled_at: "2026-11-16T19:00:00")

# Time gone by without a score.
seed_match.call(box: box_1, player_one: priya, player_two: sam, scheduled_at: "2026-12-02T19:00:00")

# Box 2.
seed_match.call(box: box_2, player_one: jordan, player_two: maria)
seed_match.call(box: box_2, player_one: maria, player_two: chloe, scheduled_at: "2026-12-08T19:30:00")
seed_match.call(box: box_2, player_one: tom, player_two: chloe, scheduled_at: "2026-12-11T18:00:00")

[
  [jordan, tom, "2026-11-05T18:00:00", [[11, 8], [11, 13], [11, 5], [11, 9]]],
  [maria, tom, "2026-11-08T10:00:00", [[11, 7], [9, 11], [11, 4], [11, 6]]],
  [jordan, keiko, "2026-11-10T19:00:00", [[11, 9], [6, 11], [11, 8], [7, 11], [8, 11]]],
  [jordan, chloe, "2026-11-19T18:30:00", [[11, 3], [11, 7], [11, 5]]],
  [tom, keiko, "2026-11-22T10:30:00", [[11, 9], [11, 13], [8, 11], [11, 7], [14, 12]]],
  [keiko, chloe, "2026-12-01T19:00:00", [[11, 9], [5, 11], [8, 11], [9, 11]]]
].each do |player_one, player_two, scheduled_at, games|
  seed_scored_match.call(box: box_2, player_one:, player_two:, scheduled_at:, games:, entered_by: player_two)
end

seed_scored_match.call(box: box_2, player_one: maria, player_two: keiko, scheduled_at: "2026-12-03T18:00:00",
  games: [[11, 6], [11, 9], [13, 11]], entered_by: maria, entered_at: "2026-12-03T19:00:00", confirmed: false)

# Box 3.
seed_match.call(box: box_3, player_one: raj, player_two: owen, scheduled_at: "2026-12-09T19:00:00")
seed_match.call(box: box_3, player_one: hannah, player_two: owen, scheduled_at: "2026-12-12T10:00:00")
seed_match.call(box: box_3, player_one: fatima, player_two: owen, scheduled_at: "2026-12-03T18:00:00")
seed_cancelled_match.call(box: box_3, player_one: hannah, player_two: owen, scheduled_at: "2026-11-20T18:00:00")

[
  [raj, hannah, "2026-11-04T18:00:00", [[11, 5], [11, 8], [11, 9]]],
  [raj, luis, "2026-11-11T19:00:00", [[11, 7], [9, 11], [11, 6], [10, 12], [8, 11]]],
  [hannah, luis, "2026-11-13T18:30:00", [[11, 8], [11, 9], [7, 11], [11, 4]]],
  [raj, fatima, "2026-11-17T19:30:00", [[11, 6], [12, 10], [9, 11], [11, 8]]],
  [hannah, fatima, "2026-11-25T18:00:00", [[11, 9], [6, 11], [11, 7], [9, 11], [10, 12]]],
  [luis, fatima, "2026-11-27T10:00:00", [[11, 4], [11, 6], [11, 9]]]
].each do |player_one, player_two, scheduled_at, games|
  seed_scored_match.call(box: box_3, player_one:, player_two:, scheduled_at:, games:, entered_by: player_one)
end

seed_scored_match.call(box: box_3, player_one: luis, player_two: owen, scheduled_at: "2026-12-04T18:30:00",
  games: [[11, 8], [9, 11], [11, 6], [11, 7]], entered_by: owen, entered_at: "2026-12-04T19:45:00", confirmed: false)
