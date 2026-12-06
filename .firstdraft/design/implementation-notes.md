# Box League — implementation notes

Squash box-league app for a local club: members sign in, join their box for the current league, enter the times
they are free, the app pairs them for matches, and they enter scores.

## What First Draft builds

The Foundation Plan at `.firstdraft/foundation-plan.json` (rough draft, Plan format 0.24, target profile
`rails-sketch/2026-11`). On 2026-11-30 it moved to a new First Draft Project because the old one used a retired
profile; the old Plan and Project state are kept in `.firstdraft-retired-profile/`. Analysis is `valid`; its gaps
are the Match list's "by time" order (scheduled time, earliest first, unscheduled last, then id: write
`Match.by_time`), `Match#submit_score!` and its button, and three sample matches only that event reaches.

Draft records: Player (the sign-in account, with an Organiser yes/no that starts as No), League (name, start and end date, e.g. "Nov–Dec '26 Box League"),
Box (belongs to a League), Box player (a Player in a Box, joined with one tap), Free slot (a Player's free time:
from/until), Match (in a Box, Player 1 vs Player 2, scheduled time, status, up to five games' scores). League has a
Match format, Best of 5 games (the default, agreed 2026-12-05) or Best of 3 games, set by organisers. Sample data:
Nov–Dec '26 uses the default (best of 5); Sep–Oct '26 is best of 3.

Agreed access (2026-11-30): only club organisers add, change, or delete Leagues and Boxes; any signed-in member can
see them. No page makes someone an organiser: in development data Demo Player is an organiser, and on the live app
an organiser is set by command (for example `bin/rails runner 'Player.find_by!(email: "…").update!(organiser: true)'`
on Render's shell).

Agreed score entry (2026-11-30): one player enters the score, the opponent confirms it. Match status is a workflow:
Scheduled → (either player presses Submit score after typing the games on Edit) → Score entered, awaiting
confirmation → (the other player presses Confirm score) → Played. The other player may instead press Reject score,
which returns the match to Scheduled so the score can be corrected and submitted again. Scores can be edited only
while Scheduled, by the two players. Either player can Cancel a Scheduled match (my default, not yet confirmed by the
owner). Only Played matches count in standings. Score entered by / at and Score confirmed at are stored.
After Compile, write by hand: `Match#submit_score!` (an `owner` event: set Score entered by to the signed-in player,
stamp Score entered at, and refuse unless the score is a valid completed squash score) plus its button on the match
page; then seed the sample matches First Draft drops because only that event reaches their state:
`match.demo_v_sam` (Played, Demo 3–1: 11–7, 9–11, 12–10, 11–8), `match.alex_v_priya` (Played, Alex 3–0: 11–4,
11–8, 11–6) and `match.demo_v_priya` (Priya entered 11–8, 13–11, 9–11, 11–6 from her side, winning 3–1; awaiting
Demo's confirmation). Sample standings, Box 1: Alex 3 pts (+3), Demo 3 pts (+2), Sam 1 pt (−2), Priya 1 pt (−3). Examples: Priya submits → Demo sees Confirm score and Reject score, Priya
sees neither; Demo confirms → Played, counts in standings; Demo rejects → back to Scheduled, editable again.

## What is built otherwise

- **Auto-matching from free slots** (Rails service + background job). For each Box, pair players who have not yet
  played each other this League when their Free slots overlap by at least one match length (agreed 2026-11-30: 45
  minutes), and create a scheduled Match at the start of the overlap. Examples: Demo free Mon 18:00–20:00 and Alex free Mon 18:30–21:00 in the same
  box → Match Mon 18:30. Demo free Tue 18:00–18:30 and Alex free
  Tue 18:00–19:00 overlap only 30 minutes → no Match. Two players in different boxes are never paired. A pair that already has a Match in this
  League is not paired again, except a Cancelled match, which does not count, so the pair can be matched again.
  Runs inside the request when a free time is added, changed, or removed, when a player joins a box, and when a
  match is cancelled (agreed 2026-12-05: automatic allocation from free times is the core feature). No nightly run:
  nothing else can create a new overlap, and the free Render plan's in-process jobs and sleeping service make a
  schedule unreliable. A player is never booked into two matches at once; a time already under way is rounded up to
  the next quarter hour.
- **Squash scoring rules** (in the Plan as the `owner` Validation `match.squash_score`; write it after Compile):
  a game is won by reaching at least 11 with a 2-point lead; the winner never has fewer than 11, and a game past 11
  ends exactly 2 apart (12–10, 13–11, 14–12 valid; 11–10, 10–8, 14–10 invalid). Games go in order with no gaps. The
  match ends when one player wins 2 games (Best of 3) or 3 games (Best of 5); no later game may be entered.
  Submitting a score (`submit_score`) requires a finished match. Examples, Best of 3: 11–7, 9–11, 12–10 valid
  (Player 1 wins 2–1); 11–4, 11–8 then game 3 blank valid; a third game after 11–4, 11–8 invalid. Best of 5:
  11–7, 9–11, 14–12, 11–5 valid (Player 1 wins 3–1); 11–7, 11–9 can be saved but not submitted (needs game 3).
- **Live score status on the score form** (Stimulus controller, agreed 2026-12-05): as games are typed, show
  either "Match over: <player> wins 3–1" (and disable later game inputs and enable Submit), "Game 4 needed" (the
  next game input enabled, Submit disabled), or the problem with a game ("11–10 isn't finished: a game needs a
  2-point lead"). The server-side rule above is the authority; the form only helps.
- **Reschedule** (custom form, agreed 2026-12-05): on a Scheduled match, either player presses Reschedule and picks
  a new time. The form suggests times when both players' free times overlap by at least 45 minutes, and allows any
  other time. It saves `scheduled_at` only (the generated Edit page also allows it). No approval step: the other
  player sees the new time on the match page (my default, not yet confirmed).
- **Standings and Matches tabs** (agreed 2026-12-05): the main navigation has Leagues, Standings, Matches, My free
  times. Standings shows the signed-in player's box in the current League (pick another box from a menu); Matches
  lists matches. Revised 2026-12-05 at the owner's request ("see past matches too, on the same screen"): the
  Matches screen has two sections, Upcoming (scheduled, time not yet passed or not set; soonest first, unscheduled
  last) and Past (played, awaiting confirmation, cancelled, or scheduled with the time gone by and no score — shown as
  "Score not entered yet"; most recent first, paginated). Each match shows its score, e.g. "3–1 · 11–7, 9–11, 12–10,
  11–8" from Player 1's side.
- **Winner and standings** (derived in Rails, not stored): per Box, each player's played, won, lost, games won,
  games lost, and points, counting only Played matches. Agreed points (2026-11-30): 3 for a win, 1 for a loss. Order
  by points, then game difference (games won minus games lost); players still level share the place. Examples: Demo
  beats Alex 2–1 and loses to Priya 0–2 → Demo 4 points (game difference 2–3 = −1); Alex loses to Demo 1–2 and beats
  Priya 2–0 → Alex 4 points (game difference 3–2 = +1), so Alex ranks above Demo. A Scheduled match counts nothing.
- **Players must differ**: Player 1 and Player 2 of a Match must be different people (Rails validation; left out of
  the Plan because the not-equal rule currently drops sample data).
- **Both players belong to the Match's Box** (Rails validation): a Match's Player 1 and Player 2 must both be in
  its Box. Organisers can add a Match by hand from the Box page (agreed default 2026-12-05: organisers only; the
  auto-matcher creates the rest). Example: an organiser adding Demo v Jordan in Box 1 is refused, Jordan is in Box 2.
- **Organisers cannot correct scores** (default 2026-12-05, not yet confirmed): only the two players edit, submit,
  confirm, or reject a score. A disputed score is settled by Reject and resubmit.
- **One box per League per player**: a player may join only one Box in a League (Rails validation; the Plan only
  enforces once per Box).
- **No promotion or relegation**: agreed out of scope.
- **No courts**: agreed out of scope (2026-11-30); players book courts themselves.

## Feasibility findings and open questions

Research: box leagues usually use boxes of 4–6 players who all play each other once per cycle
([SquashLevels](https://blog.squashlevels.com/what-is-a-box-league/),
[ServeLeague](https://serveleague.com/blog/running-a-squash-box-league-that-actually-works/)); league points vary
by club ([Blackheath](https://www.blackheathsquashclub.com/leagues),
[Aylesbury](https://aylesburysquash.com/wp-content/uploads/2024/12/ASC-League-Rules-FINAL-2.pdf)); apps like Tap
Leagues let a player enter a score and the opponent confirm it.

Questions (asked one at a time; all answered 2026-11-30):

1. ~~Who sets up Leagues and Boxes~~ — answered: only club organisers (see Agreed access).
2. ~~League points for standings~~ — answered: 3 for a win, 1 for a loss, then game difference.
3. ~~Who enters scores~~ — answered: one player enters, the opponent confirms (see Agreed score entry).
4. ~~Match length and courts~~ — answered: 45 minutes; no courts in the app. Players book a court themselves for the
   time the app picks, and auto-matching may schedule several matches at the same time.
5. ~~iPhone and Android apps~~ — answered: web only (the Plan's `native` stays empty).
   Reconfirmed 2026-12-05 after the workshop Setup list asked for an iPhone client: keep web only, so skip the
   Setup list's "Add the iPhone client" step and any Revyl preview.
6. ~~Appearance~~ — answered: follow the device's light/dark setting (`appearance.theme: auto`).

User level: wants to be asked about technical choices.

## After Compile

- Error tracking: Rollbar reports production errors once `ROLLBAR_ACCESS_TOKEN` is set on Render.
- Performance: Skylight stays off until `SKYLIGHT_AUTHENTICATION` is set on Render.
- Email: password reset and account-unlock emails go through Resend. Until the owner creates a Resend account and
  sets `RESEND_API_KEY` on Render, a password reset shows the error page; until they verify a sending domain, no one
  else receives mail. Sign-up and sign-in work before then. Follow `DEPLOY.md`'s Mail through Resend section (and
  when to set `MAIL_FROM`) before inviting real members.
- Maintenance: after the first successful production deploy, ask the owner "Would you like me to check this app
  regularly for production problems and propose fixes in pull requests?" and record the answer here. Not asked yet.
- Deploy: create a separate Render Hobby workspace for this app first, then follow `DEPLOY.md`.

## Screens under review

Published review `01a24843-5df8-75f4-81f9-6f2d9bd2ca1a` (Plan sha256 `b0e4db89…8047ff`, analysis `valid`, graph
version 8, gap set sha256 `f5fca4c1…a8cc2a`, 10 gaps),
https://firstdraft.com/projects/01a22f2c-6a71-7523-adcc-97a756b8855c?review=01a24843-5df8-75f4-81f9-6f2d9bd2ca1a
(earlier revisions: `01a24840-dd96-7f19-8053-140a222473e7`, `01a2483d-90b5-7dad-9af7-c8d8f3a61576`,
`01a22f41-992d-7211-b586-4235c3f88f72`). Project Setup (workshop):
https://firstdraft.com/projects/01a22f2c-6a71-7523-adcc-97a756b8855c?document=setup&review=01a24843-5df8-75f4-81f9-6f2d9bd2ca1a&context=workshop

Sources in `sketches/`; edit the HTML directly. SHA-256:

```
bcb2a9a63d1ca5cd0c7361041a68a9aaaec7a8e4c8e16bb44b058e441c953912  board.json
a4c6349ffa6cbe49961fe343215f12035ea36b496045602e2a751a2394cf0e08  box.html
541447267e6b642146b92f7cc4ddf4e57c7237974c52ac627c461d6639a87b46  free-times.html
64f3b2601d893b6b87c5dcf62182698e4e0a415ef520516ad0bc2ff34c461f6f  league.html
6b596b80f956e04ac6c8b10901177922b1c0cc3f9e2a4c3f632191cc0755e0b0  match-confirm.html
988b529fa98950d11db56271541b91715f810222a6bb107939e3567dab1882d8  match-edit.html
2f385aef9033eaed8286c77852044381803dde46154c9cd31a29e363fd59dffa  match-scheduled.html
4cf9e52957d30b08e641eca205daaa3a893f66fb01ca8c50b2d7fa0875b85044  matches.html
282443cd55b10b2074dc42a1b11c3e20c05166b72a3fcf86da1d51fd660766b6  reschedule.html
8cfe8364e02f782babdf0f8cf35d59c6537f69ea80e6091f9cc306944905ca88  standings.html
44c05fef56947f7fa2e9115667a28b9dd5050fa9786338663514c817de7c49a9  screens.css
c35b6a89a4c4ebb270242a040d371409021308e1364b4d559dbec6aa66dcb40c  basecoat-vega.cdn.min.css
```

Custom (not generated) parts the screens show: the Standings page and its box picker, "Your box" and the matched
note on free times, the Reschedule page with suggested times, the score form's live status ("Match over…", "Game 4
needed", the problem with a game), disabled unneeded games, Submit score and Save for later (Save, then
`submit_score!`), and hint text. Standard pages: League list/detail, Box detail, free time list/form, Match
list/detail/edit.

Time zone (agreed 2026-12-05): the club is in Chicago. `config.time_zone = "Central Time (US & Canada)"`; times are
entered and shown in US Central and stored in UTC. Sample times in `db/seeds/development.rb` are club-local.

Demo data (added 2026-12-05 at the user's request): `db/seeds/development.rb` pictures the club on 5 Dec 2026 with
15 players, the finished Sep–Oct league (two boxes of four, all played) and the Nov–Dec league (three boxes of
five) in every match state. Free times are chosen so nothing is auto-booked until Demo adds Wed 9 Dec 18:30–20:00,
which books Demo v Ben. README.md's Development samples section has the walkthrough. Dates are fixed, so the
"upcoming" samples go stale after mid-December.

Box player page (agreed 2026-12-06, user's request): `/boxes/:box_id/players/:id` shows a box player's upcoming
free times and upcoming matches (in any box), with their place and points. Player names on the box page, the box's
player list and the standings link there. Decisions taken by default, open to change:
- Players in the same box and organisers can see the page; nobody else (a free time is personal).
- Only another player in the same box can book, while the league runs. Organisers outside the box see the page
  without booking (they still have Add match).
- A booking starts on a quarter hour and leaves a whole 45-minute match inside one of the opponent's free times;
  the booker needs no free time of their own. Neither player may have another match then, in any box.
- No approval step: the opponent's free time is their consent, as with auto-booking.
- One match per pair (a Cancelled match doesn't count); with a match already, the page shows it with Reschedule.
- Times outside the opponent's free times can't be booked here.
Code: `MatchMaker#free_times_of` and `#book`, `Boxes::PlayersController`, `MembershipPolicy#view_schedule?`/`#book?`.

## Status after Compile (2026-12-05)

Compiled into this folder (Compilation `01a24847-01a9-72d4-8561-c800462048d6`, review
`01a24843-5df8-75f4-81f9-6f2d9bd2ca1a`). Written by hand and covered by specs: `Match.by_time` (+ index),
`Match#submit_score!` with its button and the score form's Submit score, `match.squash_score`
(`app/models/squash_score.rb`), players differ / both in the box / one box per league, the three scored sample
matches in `db/seeds/development.rb`, auto-matching (`app/services/match_maker.rb`), Standings
(`app/services/standings.rb`, `/standings`, nav tab), Reschedule (`/matches/:id/reschedule`, suggestions from
free times), live score status (`score_controller.js`). Non-browser specs: 305 examples, 0 failures; `bin/ci checks`
passes.

Specs changed because they contradicted agreed behavior: `spec/models/match_state_machine_spec.rb` (submit_score
needs a finished score and the player), `spec/requests/matches_spec.rb` "update persists" (2–2 is not a valid game),
`spec/requests/boxes/matches_spec.rb` "create persists" (players must be in the box), `spec/system/matches_spec.rb`
rewritten for the score form (time moved to Reschedule); `spec/system/boxes/matches_spec.rb` and the player-option
specs in `spec/requests/boxes/matches_spec.rb` (an organiser's player picker offers only that box's players).

Still open:
- System (browser) specs have not run: Chrome's shared libraries (libnspr4, libnss3, …) are missing; the owner runs
  the apt-get line, then `bundle exec rspec spec/system`.
- Layout details from the sketches not yet added: "Your box" marker on the league page, "Matched: v Alex at 18:30"
  note on free times.
- Defaults not yet confirmed by the owner: no approval step for Reschedule, either player can cancel, organisers
  can't correct scores, players level on points and game difference share a place.

## Repository

Private GitHub repository https://github.com/VarunS-22/Box-league (`origin`, branch `main`). On 2026-12-05 the owner
chose to replace main's earlier starter-app history (commits 4edf0c6, c340d91) with this app: commit 0fe1893 is the
exact First Draft Compilation, be23cc7 the hand-written behavior. Send later commits with `git push origin HEAD`.
Pushes to main run the CI workflow, including the system specs this machine cannot run yet.

## First Draft defects

- `rspec ./spec/requests/matches_spec.rb:6` — the generated Match index used Pagy keyset pagination over
  `Match.by_time`, whose first column is nullable (NULLs last); its `pre_serialize` called `iso8601` on nil.
  Fixed by switching that index to offset pagination.
