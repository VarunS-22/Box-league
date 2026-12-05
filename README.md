# Box League

This app started with First Draft. Replace this paragraph with a description of the product, who uses it, and its main workflows.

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
The specs that [Behavior to write](#behavior-to-write) names fail, and the pages it names deny or raise, until you
write that behavior. Write all of it before the first preview, in the order [AGENTS.md](AGENTS.md) gives.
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

- Email: `demo@example.com`; initial password: `password`.

- Email: `alex@example.com`; initial password: `password`.

- Email: `priya@example.com`; initial password: `password`.

- Email: `sam@example.com`; initial password: `password`.

- Email: `jordan@example.com`; initial password: `password`.

- Email: `maria@example.com`; initial password: `password`.

- Email: `tom@example.com`; initial password: `password`.

- Email: `keiko@example.com`; initial password: `password`.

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
Until you write the behavior under [Behavior to write](#behavior-to-write), the Tests: RSpec step, in
the `specs` group, fails through it, and so does the Tests: System step, in the `system` group, when a system spec
visits a page that calls an unwritten scope or Policy; every other step should pass.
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
This README lists every gap in `.firstdraft/gaps.json`, so nothing First Draft left out is recorded only there.
Each is under [Behavior to write](#behavior-to-write).

## Behavior to write

First Draft did not write the behavior below, or wrote only part of it. Where an item names a spec, that spec fails
until you write the item, and where First Draft could not derive an item's example, the spec holds a placeholder
example that raises `NotImplementedError` and says what the real example should check. While any of those specs fail,
`bin/ci` fails, and so does the CI workflow of a repository published to GitHub. Once the Render service exists,
Render deploys a pushed commit automatically only after its checks pass, so no later push goes live while they fail. A
changed service setting in `render.yaml` still syncs, as [Code deploys and Blueprint
sync](DEPLOY.md#code-deploys-and-blueprint-sync) explains. Creating the service deploys `main`'s newest commit, and a
failed check did not hold that deploy back when it was tested, so check that commit first, as [First
deploy](DEPLOY.md#first-deploy) says. An item that names no spec has none yet, so add one as you write it. Before the
first preview, write every item and replace every placeholder example with a real one. Delete an entry once its specs
pass; when none remain, delete this section and the sentences that link to it. [AGENTS.md](AGENTS.md) gives the order
of work, says what to do when you think an entry should change or go, and says how to treat any other failure and when
a spec may change.

### Pages and actions

Each scope below raises `NotImplementedError` until you write it, so every page that calls it raises too and the
specs that request those pages fail. `NotImplementedError` is a `ScriptError`, not a `StandardError`, so
`rescue => error` does not catch it, and in production every request that reaches one answers 500.

- **`Match.by_time`** (`app/models/match.rb`) orders records by scheduled_at ascending with nulls last, then id ascending. No database index backs it. The Match index (`/matches`) calls it, so that page raises until it is written. `spec/requests/matches_spec.rb` requests that page. `spec/models/match_spec.rb` has a placeholder example for it.

No generated page, route, or action fires the events below, so a record changes state through one only when code
you add calls it. Some events belong to a button, with its route and controller action, and some to a job or another
caller. Each event's State Machine spec has a placeholder example that raises `NotImplementedError` until you write
a real example of what you add and delete the placeholder.

- **`Match#submit_score!`** (`app/controllers/matches_controller.rb`) moves `status` from `scheduled` to `awaiting_confirmation`, as the transition `match.status.submit_score` at `/application/entities/5/fields/1/settings/transitions/0` in `.firstdraft/submitted-foundation-plan.json` says, but no generated page, route, or action calls it. The event itself raises until you write it, as its entry under Rules says. The Plan says an Account that `match.enter_score` allows on the record may fire it, but First Draft generates a button only for an event it wrote. Add the code that calls it: a button with its route and controller action, or another caller such as a job. `spec/models/match_state_machine_spec.rb` has a placeholder example for it.

### Rules

Each Validation below is declared with `validate` and an empty private method in its model, so records it should
reject still save. Rails calls the method on every validation, so it never raises. Add the error in that method, or
replace the declaration with the Rails validator that expresses the rule; its spec expects the error kind that
validator adds, such as `:taken` or `:greater_than`. A spec that names its Validation fails with an ordinary
expectation error until the rule is written; where First Draft could not build a record the rule rejects, that spec
is a placeholder.

- **`Match#squash_score`** (`app/models/match.rb`) enforces the Validation `match.squash_score` at `/application/entities/5/validations/0` in `.firstdraft/submitted-foundation-plan.json`. Its `owner` description says what it enforces: Every game entered is a finished squash game: the winner has at least 11 points and wins by 2 or more, and a game that goes past 11 ends exactly 2 apart (11–9, 12–10 and 14–12 are valid; 11–10, 10–8 and 14–10 are not). Games are entered in order with no gaps, and no game is entered after one player has already won the match: 2 games in a League set to Best of 3 games, 3 games in Best of 5 games. Until then the model accepts records it should reject. `spec/models/match_spec.rb` has a placeholder example for it.

Each event below raises `NotImplementedError` until you write it, and so do its non-bang form and `may_` predicate.
A details page has a button only for an event First Draft wrote, so no generated page fires one of these, and only
its State Machine examples fail. Development seeds and spec setup never
fire one: a development record whose state needs one is left out of `db/seeds/development.rb`, and an example whose
setup needs one is listed under Test coverage to complete.

- **`Match#submit_score!`** (`app/models/match.rb`) moves `status` from `scheduled` to `awaiting_confirmation` and sets `score_entered_at` to the current time, as the transition `match.status.submit_score` at `/application/entities/5/fields/1/settings/transitions/0` in `.firstdraft/submitted-foundation-plan.json` says. Its `owner` description says the rest: Records the player who pressed it as Score entered by. Allowed only when the score is a finished match under the League's Match format: one player has won 2 games (Best of 3 games) or 3 games (Best of 5 games), and every game passes the squash scoring rule. Until then, `submit_score!`, `submit_score`, and `may_submit_score?` raise. Add `event :submit_score` to the `aasm :status` block and delete the three stub methods below it. `spec/models/match_state_machine_spec.rb` covers it and has a placeholder example for the rest.

### Data

First Draft did not generate the items below, or generated only part of each, and no spec covers them yet. Each
entry names the file where the item belongs and its place in the Plan, and says what is missing.

- **`match.demo_v_sam`** (`db/seeds/development.rb`) at `/application/development_data/27`, **`match.alex_v_priya`** (`db/seeds/development.rb`) at `/application/development_data/28`, and **`match.demo_v_priya`** (`db/seeds/development.rb`) at `/application/development_data/31` in `.firstdraft/submitted-foundation-plan.json`: Required Field match.status has no target-compatible seed value. The generated development seed omits this record and dependent links.

- **`match.demo_v_sam`** (`db/seeds/development.rb`) at `/application/development_data/27/fields/1/value`, **`match.alex_v_priya`** (`db/seeds/development.rb`) at `/application/development_data/28/fields/1/value`, and **`match.demo_v_priya`** (`db/seeds/development.rb`) at `/application/development_data/31/fields/1/value` in `.firstdraft/submitted-foundation-plan.json`: Reaching the authored State Machine value fires match.status.submit_score, which First Draft did not write. The generated development seed omits this Field value.

## Test coverage to complete

The following behaviors do not yet have runnable tests. Each entry describes the missing setup or implementation
work and the next step.

- **Match: confirm_score allows the authorized account and denies other accounts** (`spec/policies/match_policy_spec.rb`): Match.score_entered_by must be another account; setup has only one. Create a record satisfying this Policy and two accounts, then check the allowed and denied results.

- **Match: confirm_score shows only records visible to the account** (`spec/policies/match_policy_spec.rb`): Match.score_entered_by must be another account; setup has only one. Create records visible to two different accounts, then check that each account sees only its records.

- **Match: cancel refuses status awaiting_confirmation** (`spec/requests/matches_spec.rb`): Match assigns status both "scheduled" and "awaiting_confirmation"; setup cannot satisfy both. Create a match in that state that the account reaches through its details page, with the account and the values the example needs, then add this request example.

- **Match: confirm_score moves status from awaiting_confirmation to played** (`spec/requests/matches_spec.rb`): Match.score_entered_by must be another account; setup has only one; Match.status requires match.status = "awaiting_confirmation", but reaching it fires match.status.submit_score, which First Draft did not write. Create a match in that state that the account reaches through its details page, with the account and the values the example needs, then add this request example.

- **Match: confirm_score refuses another account** (`spec/requests/matches_spec.rb`): Match.score_entered_by must be another account; setup has only one; Match.status requires match.status = "awaiting_confirmation", but reaching it fires match.status.submit_score, which First Draft did not write; match.opponent_of_score_entry may admit an account unrelated to the record, so setup does not know whether the action finds this record for another account, refuses it, or fires the event. Create a match in that state that the account reaches through its details page, with the account and the values the example needs, then add this request example.

- **Match: confirm_score refuses status scheduled** (`spec/requests/matches_spec.rb`): Match.score_entered_by must be another account; setup has only one. Create a match in that state that the account reaches through its details page, with the account and the values the example needs, then add this request example.

- **Match: confirm_score sends a guest to sign in** (`spec/requests/matches_spec.rb`): Match.score_entered_by must be another account; setup has only one; Match.status requires match.status = "awaiting_confirmation", but reaching it fires match.status.submit_score, which First Draft did not write. Create a match in that state that the account reaches through its details page, with the account and the values the example needs, then add this request example.

- **Match: reject_score moves status from awaiting_confirmation to scheduled** (`spec/requests/matches_spec.rb`): Match.score_entered_by must be another account; setup has only one; Match.status requires match.status = "awaiting_confirmation", but reaching it fires match.status.submit_score, which First Draft did not write. Create a match in that state that the account reaches through its details page, with the account and the values the example needs, then add this request example.

- **Match: reject_score refuses another account** (`spec/requests/matches_spec.rb`): Match.score_entered_by must be another account; setup has only one; Match.status requires match.status = "awaiting_confirmation", but reaching it fires match.status.submit_score, which First Draft did not write; match.opponent_of_score_entry may admit an account unrelated to the record, so setup does not know whether the action finds this record for another account, refuses it, or fires the event. Create a match in that state that the account reaches through its details page, with the account and the values the example needs, then add this request example.

- **Match: reject_score refuses status scheduled** (`spec/requests/matches_spec.rb`): Match.score_entered_by must be another account; setup has only one. Create a match in that state that the account reaches through its details page, with the account and the values the example needs, then add this request example.

- **Match: reject_score sends a guest to sign in** (`spec/requests/matches_spec.rb`): Match.score_entered_by must be another account; setup has only one; Match.status requires match.status = "awaiting_confirmation", but reaching it fires match.status.submit_score, which First Draft did not write. Create a match in that state that the account reaches through its details page, with the account and the values the example needs, then add this request example.

- **Availability: create form browser coverage** (`spec/system/availabilities_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Availability: update form browser coverage** (`spec/system/availabilities_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.
