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

Availability.find_or_create_by!(starts_at: Time.iso8601("2026-12-07T18:00:00Z"), ends_at: Time.iso8601("2026-12-07T20:00:00Z"), player: demo)

Availability.find_or_create_by!(starts_at: Time.iso8601("2026-12-10T19:00:00Z"), ends_at: Time.iso8601("2026-12-10T21:00:00Z"), player: demo)

Availability.find_or_create_by!(starts_at: Time.iso8601("2026-12-07T18:30:00Z"), ends_at: Time.iso8601("2026-12-07T21:00:00Z"), player: alex)

Availability.find_or_create_by!(starts_at: Time.iso8601("2026-12-10T19:00:00Z"), ends_at: Time.iso8601("2026-12-10T20:00:00Z"), player: priya)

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

Match.find_or_create_by!(scheduled_at: Time.iso8601("2026-12-07T18:30:00Z"), box: box_1, player_one: demo, player_two: alex)

Match.find_or_create_by!(box: box_2, player_one: jordan, player_two: maria)
