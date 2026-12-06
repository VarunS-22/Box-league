# Box League

Box League runs a squash box league for a local club. Members sign up, join one box in the current league, and
enter the times they are free. The app pairs players in the same box who haven't played yet when their free times
overlap by at least 45 minutes and books the match at the start of the overlap; players book the court themselves.
Each player in a box has a page, opened from the box or the standings, with their free times and upcoming matches;
another player in the box books a match with them there by picking a start time inside one of their free times.
After playing, one player enters the score (best of 5 games by default, or best of 3 per league) and the opponent
confirms or rejects it. Only confirmed matches count in each box's standings: 3 points for a win, 1 for a loss, then
game difference. Club organisers set up leagues and boxes and can add a match by hand.

First Draft generated the records, sign-in, permissions, and the league, box, free time, and match pages. The
auto-matching and booking from a box player's page (`app/services/match_maker.rb`,
`app/controllers/boxes/players_controller.rb`), standings (`app/services/standings.rb`), score submission, the squash
scoring rule (`app/models/squash_score.rb`), rescheduling, and the live score status
(`app/javascript/controllers/score_controller.js`) are written by hand. `.firstdraft/design/implementation-notes.md`
records the agreed rules and examples.

## Setup and run

Use the Ruby and Node versions in [`.ruby-version`](.ruby-version) and [`.node-version`](.node-version),
and PostgreSQL 18 (the schema uses `uuidv7()`). The [Dev Container](.devcontainer/devcontainer.json) supplies these
and a browser for system specs. Open the repository in that container, or install the toolchain locally, then run:

```sh
bin/setup --skip-server
npm run build
npm run build:css
bundle exec rspec
bin/dev
```

Setup installs Ruby and JavaScript dependencies and prepares the database. Without `--skip-server`, it also
starts `bin/dev`. Build the assets and run the specs before the first preview; [Checks](#checks) covers both.
The development process runs Rails and the JavaScript/CSS watchers; open
[localhost:3000](http://localhost:3000), or the forwarded application port in a Codespace.

### Local configuration

No `.env` file is required for ordinary setup. For overrides, copy [`.env.example`](.env.example) to a gitignored
`.env` or `.env.development.local`. Dotenv loads local overrides before shared files; existing process environment
values win, and tests ignore `.env.local`. Never commit secrets.

`bin/lint-env` checks env-file key names without printing values. Missing optional files are fine; unknown keys
make a direct invocation fail, while setup warns and continues. Explicit paths must exist. This checks names,
not credentials or service connectivity; features validate their configuration when used.

### Mail

Production sends mail through Resend's HTTP API; development and test keep Action Mailer's defaults, and tests
collect messages in `ActionMailer::Base.deliveries`. `ApplicationMailer` sends from `MAIL_FROM`. Until it is set,
mail comes from Resend's test sender, which delivers only to the address that owns the Resend account. Production needs `RESEND_API_KEY`; without it, the first message
raises a `KeyError` naming it. Send mail inside the request with `deliver_now`: production's in-process job queue loses a
`deliver_later` message on restart, deploy, or sleep. [DEPLOY.md](DEPLOY.md#mail-through-resend) covers the key,
the sending domain, and Resend's quotas.

### Development samples

Setup loads the disposable records in [`db/seeds/development.rb`](db/seeds/development.rb) when it initializes
the development database. To load them into an already prepared development database, run:

```sh
RAILS_ENV=development bin/rails db:seed
```

Keep these samples in the development seed file; ordinary production seeding does not load them.
Ordinary samples match their generated attribute values. If you edit those values, rerunning seeds can recreate
the original sample instead of updating your edited record.

After setup and starting the app, open `/login` on your private development preview and use an initial demo login:

Every demo login uses the initial password `password`:

- `demo@example.com`: Demo Player, a club organiser in Box 1.
- Box 1: `alex@example.com`, `priya@example.com`, `sam@example.com`, `ben@example.com`.
- Box 2: `jordan@example.com`, `maria@example.com`, `tom@example.com`, `keiko@example.com`, `chloe@example.com`.
- Box 3: `raj@example.com`, `hannah@example.com`, `luis@example.com`, `fatima@example.com`, `owen@example.com`.

The samples picture the club on Saturday 5 December 2026. The finished Sep–Oct league (best of 3) has two boxes in
which every pair played. The current Nov–Dec league (best of 5) has three boxes of five, with played matches,
scores waiting for confirmation, cancelled and overdue matches, matches booked for the coming week, and free times.
A demo, signed in as Demo:

1. **Standings** shows Box 1's table, and switches to the other boxes. Under **Leagues**, open the Sep–Oct league's
   Box 1 and choose Standings: three players finish on 7 points, and game difference separates them.
2. **Matches**: Monday's match against Alex is upcoming; under Past, Priya's score waits for Demo to confirm.
3. Open the match against Alex and choose **Reschedule**: it suggests other times both players are free.
4. **My free times**: add Wed 9 Dec from 18:30 to 20:00. It overlaps Ben's free time, so the app books Demo v Ben
   at 18:30.
5. Open **Leagues** → the Nov–Dec league → Box 1 and click **Ben Carter**: his page shows his free times and
   upcoming matches. Pick a start time in one of his free times and choose **Book match**. (If you did step 4, the
   page shows your match with Ben instead.)
6. In a second browser, sign in as Alex to see Monday's match from the other side, or as Priya to see her score
   waiting for Demo.

The dates are fixed, so after those days the upcoming matches move to Past.

These deliberately public credentials are for disposable local development Accounts only. Never reuse a real
password. Demo Accounts match by email; reseeding reapplies their mutable sample values. Seeding preserves an
existing password, so after changing it, sign in with your chosen password instead of the initial value above.
Demo Accounts are created only in development; they are not production credentials.

### Development container and Codespaces

PostgreSQL data persists across container recreation in the named volume mounted at `/var/lib/postgresql`.
Keep that PostgreSQL 18 volume root; the older `/var/lib/postgresql/data` mount is incompatible. Compose waits for
Selenium's health check before starting Rails. Run system specs serially with the configured fixed Capybara
server port.

Keep a Codespaces development port private: development includes detailed errors and web-console.
Rails admits the exact forwarded host built from the Codespace name, `PORT`, and the forwarding domain; it does not
admit sibling Codespaces. Set `PORT` when changing the application port; `rails server -p` alone does not change
that host rule. Codespaces development disables the additional CSRF Origin-header check while retaining
form-authenticity-token verification. Other development environments and production retain Rails' default Origin
validation. Action Cable's localhost-only development origins are separate: add the exact Codespaces origin if
you need to preview broadcasts there. These settings do not establish production domain policy.

The container's SSH service accepts public-key authentication for `vscode`; root/password logins and non-loopback
remote forwards are disabled. Port 2222 is not forwarded by this configuration.

Before resetting an existing volume, back up data that matters. For disposable data only, find this checkout's
exact project with `docker compose ls --all`, then run from the repository root:

```sh
docker compose --project-name PROJECT_NAME --file .devcontainer/compose.yaml down --volumes
```

Replace `PROJECT_NAME` with that exact name. This removes its containers and declared volumes; the next start
initializes a fresh database. Do not prune unrelated Docker volumes.

## Checks

After setup, build assets before running specs in a fresh checkout:

```sh
npm run build
npm run build:css
bundle exec rspec
```

Run `bundle exec rspec spec/system` for browser specs, or pass a specific spec path for a focused check. Local
system specs need Chrome; the Dev Container uses its healthy Selenium service. System visits and clicks include
accessibility checks. Native browser simulation stays upstream in Core; configure a driver when adding an
application-specific native browser scenario. Simulated user-agent checks do not establish actual device behavior.

```sh
bundle exec standardrb
bundle exec erb_lint --lint-all
npm run check
bin/ci
```

`bin/ci` builds assets and runs application tests, lint, and audits with working edits. `config/ci.rb` sorts its
steps into four groups, run in order: `setup`; `checks`, the audits, linters, `active_record_doctor`, and asset
builds; `specs`, RSpec without system specs plus a seed replant; and `system`. `bin/ci checks` runs one group, and
`bundle exec rspec --only-failures` reruns only the examples that failed last. GitHub Actions runs each group as its
own step, then runs `git diff --exit-code`, even when a group failed, to detect tracked changes produced by setup and
verification in a clean checkout.
Before changes that affect production delivery, also run `bin/production-smoke`. It requires Docker, builds the
application's image, runs its normal entrypoint with a fresh PostgreSQL database, checks applied migrations and `/up`
and `/ready`, and requires a non-root runtime user. It follows the application's declared configuration and requests
no other path. By default it builds its own image and removes it afterwards; with `PRODUCTION_SMOKE_IMAGE` set, it
tests that image instead and keeps it. In GitHub Actions, the `production-smoke` job builds the image first, with a
layer cache that only pushes to `main` write, so a pull request reads the cache and never writes it. The job then
hands that image to the script through `PRODUCTION_SMOKE_IMAGE`. Cover your application's jobs and channels in its own
tests. Core's package, security-header, and synthetic adapter and concurrency checks run upstream. After changing
development-container configuration or dependencies, rebuild it and run setup and tests inside it. Application CI does
not automatically test that environment on every pull request; add dedicated coverage if needed. These local checks do
not prove a hosted deployment or a fresh Codespace attachment.

The shared dotenv parser, synthetic setup failure cases, and Codespaces host/CSRF configuration are qualified
upstream in Core. Application CI runs its actual setup; add focused tests when application-specific script or
development-configuration changes warrant them.

Synthetic UI fixtures and accessibility-retry message checks also stay upstream. View specs cover flash and
forbidden-page rendering; actual application journeys should cover visible feedback and interaction behavior.

Use minimal FactoryBot factories in `spec/factories`, with scenario values and relationships visible in the spec.
Use `build` when persistence is unnecessary; keep request payloads and authentication setup explicit. WebMock
blocks external HTTP in specs. Bullet catches exercised association N+1 paths; use `n_plus_one_control` query-growth
specs for important collections and explicit-query loops. Set up fixtures before measurement. For a direct model
example, use `Bullet.profile` around the behavior; request/system collection is automatic. Unused-preload and
counter-cache advice remains advisory in development.

When changing relationships or deletion rules, check which related records are deleted, retained, or detached.
Use concrete model or workflow examples; the starting specs do not cover future tables automatically.

### Background job transactions

`ApplicationJob` deliberately defers enqueueing until the surrounding Active Record transaction commits and
discards work when it rolls back. This keeps workers from racing uncommitted records or receiving work for
rolled-back changes. Its two transaction specs protect the application's choice; Rails tests the mechanism.
Change the specs alongside an intentional change to that policy.

The production queue runs jobs in-process on threads, so without after-commit enqueueing a job could start before
its records are visible. Explicit after-commit enqueueing keeps the selected timing independent of the queue
backend. A queue failure or restart after commit cannot roll back the committed application transaction; this is
not atomic delivery, and a queued job is lost when the web service restarts, deploys, or sleeps. Move to a durable
queue before relying on a job; [DEPLOY.md](DEPLOY.md#health-sleeping-and-background-work) describes the tradeoff. See
[Rails transaction guidance](https://guides.rubyonrails.org/active_job_basics.html#transactional-integrity-on-jobs).

### Event buttons

A details page's event button submits to its own controller action. The action asks the page's checks and the
event's Policy of the record as it loaded it, then fires the event, whose bang method locks and reloads the row. Of
two requests that loaded one state, the second is refused when the event cannot leave the new state. The lock
covers the state, not the check: a change to who owns the record, or to anything else the Policy reads, that
commits between the check and the event is not seen, and the event still fires. Where that matters, take the lock
before the check, for example with `with_lock`.

## Continue development

Every file is ordinary application source. Extend or replace it directly with Rails and established libraries.
Read [UI.md](UI.md) for component and interaction conventions and its [Assets guide](UI.md#assets) for the build
pipeline and adding a previously unused picker. Read [AGENTS.md](AGENTS.md) for agent guidance and
[DEPLOY.md](DEPLOY.md) for deployment, email, domain policy, and the policy drafts to complete before launch.
Retain the [MIT notice](licenses/first-draft-MIT.txt) for the starter code and the required third-party notices
under [licenses](licenses).

Rails model/scaffold generators use RSpec and FactoryBot. Complete their pending request examples and meaningful
factory relationships when adding behavior; generated empty attributes are not an application scenario.

Application table generators default to UUID primary/reference keys and PostgreSQL 18's `uuidv7()` primary-key
default. An explicit `--primary-key-type=bigint` keeps Rails' bigint output, including references; choose each
reference type to match its target when mixing key types. Existing tables retain their types/defaults. Framework
migrations have their own templates: Active Storage, Action Text, and Action Mailbox may use the generator key type
but retain `gen_random_uuid()` for UUID defaults. Check unrun framework migrations when changing this setting.

If retained, `.firstdraft/submitted-foundation-plan.json` and `.firstdraft/gaps.json` record the compiled Plan and its
reviewed support gaps, and `.firstdraft/design/implementation-notes.md` may contain product decisions and open
questions. Read them before feature work. The Plan and gaps are never updated; where the code disagrees with them,
the code wins. The `.firstdraft/` directory is removable context; setup, runtime, preview, and tests do not require
it. Inspect the actual application before claiming a feature is complete or choosing a second implementation.
Every gap in `.firstdraft/gaps.json` has been written: the match list order (`Match.by_time`), `Match#submit_score!`
and its button, the `match.squash_score` rule, and the three scored sample matches in `db/seeds/development.rb`.

## Test coverage to complete

- **Browser specs not yet run on this machine** (`spec/system/`): the system specs, including the new
  `spec/system/matches_spec.rb` (score form and Reschedule) and `spec/system/availabilities_spec.rb` (free time forms
  and booking), need Chrome, whose shared libraries are not installed here yet. Run `bundle exec rspec spec/system`
  once they are, and fix what fails.
- **Box player page in a browser**: request, policy and service specs cover the page and booking; it has no system
  spec yet, and its layout hasn't been checked in a real browser at narrow and desktop widths.
