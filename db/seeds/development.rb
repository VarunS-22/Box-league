require "bigdecimal"
require "date"
require "time"

demo = Player.find_or_initialize_by(email: "demo@example.com")
demo.assign_attributes(name: "Demo Player", organiser: true, account_status: 2)
demo.password = "password" if demo.new_record? || !demo.password?
demo.save!

alex = Player.find_or_initialize_by(email: "alex@example.com")
alex.assign_attributes(name: "Alex Morgan", account_status: 2)
alex.password = "password" if alex.new_record? || !alex.password?
alex.save!

priya = Player.find_or_initialize_by(email: "priya@example.com")
priya.assign_attributes(name: "Priya Shah", account_status: 2)
priya.password = "password" if priya.new_record? || !priya.password?
priya.save!

sam = Player.find_or_initialize_by(email: "sam@example.com")
sam.assign_attributes(name: "Sam Okafor", account_status: 2)
sam.password = "password" if sam.new_record? || !sam.password?
sam.save!

jordan = Player.find_or_initialize_by(email: "jordan@example.com")
jordan.assign_attributes(name: "Jordan Lee", account_status: 2)
jordan.password = "password" if jordan.new_record? || !jordan.password?
jordan.save!

maria = Player.find_or_initialize_by(email: "maria@example.com")
maria.assign_attributes(name: "Maria Lopez", account_status: 2)
maria.password = "password" if maria.new_record? || !maria.password?
maria.save!

tom = Player.find_or_initialize_by(email: "tom@example.com")
tom.assign_attributes(name: "Tom Becker", account_status: 2)
tom.password = "password" if tom.new_record? || !tom.password?
tom.save!

keiko = Player.find_or_initialize_by(email: "keiko@example.com")
keiko.assign_attributes(name: "Keiko Tanaka", account_status: 2)
keiko.password = "password" if keiko.new_record? || !keiko.password?
keiko.save!

sep_oct_26 = League.find_or_create_by!(name: "Sep\u2013Oct '26 Box League", starts_on: Date.iso8601("2026-09-01"), ends_on: Date.iso8601("2026-10-31"), match_format: "best_of_3")

nov_dec_26 = League.find_or_create_by!(name: "Nov\u2013Dec '26 Box League", starts_on: Date.iso8601("2026-11-01"), ends_on: Date.iso8601("2026-12-31"))

box_1 = Box.find_or_create_by!(league: nov_dec_26, name: "Box 1")

box_2 = Box.find_or_create_by!(league: nov_dec_26, name: "Box 2")

old_box_1 = Box.find_or_create_by!(league: sep_oct_26, name: "Box 1")

Availability.find_or_create_by!(starts_at: Time.zone.parse("2026-12-07T18:00:00"), ends_at: Time.zone.parse("2026-12-07T20:00:00"), player: demo)

Availability.find_or_create_by!(starts_at: Time.zone.parse("2026-12-10T19:00:00"), ends_at: Time.zone.parse("2026-12-10T21:00:00"), player: demo)

Availability.find_or_create_by!(starts_at: Time.zone.parse("2026-12-07T18:30:00"), ends_at: Time.zone.parse("2026-12-07T21:00:00"), player: alex)

Availability.find_or_create_by!(starts_at: Time.zone.parse("2026-12-10T19:00:00"), ends_at: Time.zone.parse("2026-12-10T20:00:00"), player: priya)

Membership.find_or_create_by!(box: box_1, player: demo)

Membership.find_or_create_by!(box: box_1, player: alex)

Membership.find_or_create_by!(box: box_1, player: priya)

Membership.find_or_create_by!(box: box_1, player: sam)

Membership.find_or_create_by!(box: box_2, player: jordan)

Membership.find_or_create_by!(box: box_2, player: maria)

Membership.find_or_create_by!(box: box_2, player: tom)

Membership.find_or_create_by!(box: box_2, player: keiko)

Membership.find_or_create_by!(box: old_box_1, player: demo)

Membership.find_or_create_by!(box: old_box_1, player: alex)

Match.find_or_create_by!(scheduled_at: Time.zone.parse("2026-12-07T18:30:00"), box: box_1, player_one: demo, player_two: alex)

Match.find_or_create_by!(box: box_2, player_one: jordan, player_two: maria)

# Sample times are club-local (config.time_zone, US Central).
# Played and awaiting-confirmation samples: only submit_score! reaches these states, so they fire the events the
# way players do, then keep the Plan's entry and confirmation times.
seed_scored_match = lambda do |box:, player_one:, player_two:, scheduled_at:, games:, entered_by:, entered_at:, confirmed_at: nil|
  match = Match.find_or_create_by!(box:, player_one:, player_two:, scheduled_at: Time.zone.parse(scheduled_at))
  if match.scheduled?
    games.each_with_index do |(one, two), index|
      match.public_send(:"game_#{index + 1}_player_one=", one)
      match.public_send(:"game_#{index + 1}_player_two=", two)
    end
    match.save!
    match.submit_score!(entered_by)
    match.confirm_score! if confirmed_at
    match.update_columns(score_entered_at: Time.zone.parse(entered_at), score_confirmed_at: confirmed_at && Time.zone.parse(confirmed_at))
  end
  match
end

seed_scored_match.call(box: box_1, player_one: demo, player_two: sam, scheduled_at: "2026-11-12T19:00:00",
  games: [[11, 7], [9, 11], [12, 10], [11, 8]], entered_by: sam,
  entered_at: "2026-11-12T20:00:00", confirmed_at: "2026-11-13T08:30:00")

seed_scored_match.call(box: box_1, player_one: alex, player_two: priya, scheduled_at: "2026-11-18T18:00:00",
  games: [[11, 4], [11, 8], [11, 6]], entered_by: alex,
  entered_at: "2026-11-18T19:10:00", confirmed_at: "2026-11-19T12:00:00")

seed_scored_match.call(box: box_1, player_one: demo, player_two: priya, scheduled_at: "2026-11-26T19:00:00",
  games: [[8, 11], [11, 13], [11, 9], [6, 11]], entered_by: priya,
  entered_at: "2026-11-26T20:05:00")
