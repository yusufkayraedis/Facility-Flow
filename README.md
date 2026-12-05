# FacilityFlow

FacilityFlow is a small web app for maintenance requests in campus buildings.
Students report a problem. A dispatcher sends it to the right technician.
The technician fixes it and closes it with a note.

This is a CSCI3100 course project. It is not an official CUHK service.
All people, emails and requests in the app are made up.

- **Live app:** https://facility-flow-yke-5b73b0cc3dc0.herokuapp.com
- **Repository:** https://github.com/yusufkayraedis/Facility-Flow

## Team and topic

- **Member:** Yusuf Kayra Edis (solo project)
- **Topic:** Option D, CUHK facility maintenance requests

## Features

- Log in and log out with email and password.
- Three roles: **student**, **dispatcher** and **technician**.
- Every technician has a specialty: electrical, plumbing, furniture, cleaning or security.
- A student reports a problem. They choose the building, category, location, priority and write a description.
- New requests go to the dispatcher of that building first.
- The dispatcher sends the request to a technician. Technicians with the right specialty are at the top of the list.
- The technician closes the request with a resolution note. The note is required.
- The student can reopen their own request if the problem is not really fixed. It goes back to the dispatcher.
- The student, the dispatcher and the technician can send messages on a request.
- Each request has a history. It shows every status change and every message in order.
- Lists can be filtered by building, category, priority and status.

### Statuses

`reported` → `assigned` → `resolved` → `reopened` → `assigned` → ...

### Who can do what

- **Student:** sees only their own requests. Can report a problem, send messages and reopen a resolved request.
- **Dispatcher:** sees all requests of their building. Can assign a request to a technician and send messages.
- **Technician:** sees only requests assigned to them. Can resolve a request with a note and send messages.

Buildings are separate. People cannot see requests from another building.
All checks run on the server, so typing a URL by hand does not work either.

## Demo accounts

The password for every account is `password123`.

**Students**
- amy@student.example.com
- ben@student.example.com

**University Library**
- lily@library.example.com (dispatcher)
- ken@library.example.com (electrical technician)
- mei@library.example.com (plumbing technician)
- tom@library.example.com (furniture technician)
- joy@library.example.com (cleaning technician)
- sam@library.example.com (security technician)

**Shaw College Hostel**
- henry@hostel.example.com (dispatcher)
- eric@hostel.example.com (electrical technician)
- grace@hostel.example.com (plumbing technician)

**Sports Centre**
- sara@sports.example.com (dispatcher)
- leo@sports.example.com (cleaning technician)

## Versions

- Ruby 3.3.8
- Rails 7.1.6
- SQLite for development and tests
- PostgreSQL on Heroku

## Run it on your computer

```
git clone https://github.com/yusufkayraedis/Facility-Flow.git
cd Facility-Flow
bundle config set --local without production
bundle install
bin/rails db:setup
bin/rails server
```

`bin/rails db:setup` creates the database and adds the demo data.
To reset the demo data later, run `bin/rails db:seed`.

Then open http://localhost:3000 and log in with a demo account.

## Tests

```
bundle exec rspec
bundle exec cucumber
```

- RSpec has model tests and request tests. The request tests check access by URL for each role.
- Cucumber has acceptance tests for each user story. They are in the `features` folder.
- **Results:** 67 RSpec examples and 26 Cucumber scenarios, all passing.
- **Coverage:** 95.59% line coverage (217 / 227 lines), measured by SimpleCov for RSpec and Cucumber together.
  Run both commands one after the other, then open `coverage/index.html`.
- **CI:** GitHub Actions runs both test suites on every pull request and on `main`.
  CI runs on `main`: https://github.com/yusufkayraedis/Facility-Flow/actions/workflows/ci.yml?query=branch%3Amain

  This page lists every CI run on `main`. The newest run is at the top, and it is the run for the submitted version.
  I give this page and not one run, because every new commit (also a README change) starts a new run.
  So a link to one run would not point to the last version any more.

## One TDD/BDD example

**User story** (`features/assign_and_resolve.feature`):

> As a dispatcher and as a technician,
> so that each issue reaches the right person and gets fixed,
> I want requests to be assigned to a technician, who resolves them with a note.

This was built in pull request [#3](https://github.com/yusufkayraedis/Facility-Flow/pull/3), in four commits:

1. 🔴 [`5f7391d`](https://github.com/yusufkayraedis/Facility-Flow/commit/5f7391d) Cucumber scenarios first. They failed because the page had no assign or resolve form.
2. 🔴 [`37473aa`](https://github.com/yusufkayraedis/Facility-Flow/commit/37473aa) RSpec model tests for `assign`, `resolve` and the status history. They failed because the methods did not exist.
3. 🟢 [`cba7c7d`](https://github.com/yusufkayraedis/Facility-Flow/commit/cba7c7d) Model code. The RSpec tests passed.
4. 🟢 [`dc387cb`](https://github.com/yusufkayraedis/Facility-Flow/commit/dc387cb) Forms on the request page. The Cucumber scenarios passed.

Other features were built in the same way: tests first, then code, one pull request for each feature.
CI also helped once: in pull request [#9](https://github.com/yusufkayraedis/Facility-Flow/pull/9) it failed because the seed data was loaded into the test database. This was fixed before the merge.

## Why I did some things

- **Demo accounts on the login page.** All demo emails and the password are on the login page. So TAs can log in fast without looking for them in this file.
- **No sign-up page.** The course policy says no real accounts and no CUHK systems. So all accounts come from the seed data.
- **"CSCI3100 course demo" label and no CUHK logo.** The course policy says the app must not look like an official CUHK service.
- **Requests go to the dispatcher first.** One person checks each new request and sends it to the right technician. This is closer to how real maintenance teams work.
- **Technicians only see their own tasks.** They do not need other requests, and it keeps each request private.
- **Checks on the server.** Every page and action checks the role and the building. Hiding a button is not enough, because people can type a URL by hand.
- **Status history and messages in one list.** The student and the staff can see everything that happened to a request in one place.
- **CI runs on Ubuntu 24.04.** Ruby 3.3.8 is not ready on the newest Ubuntu image on GitHub, so I chose 24.04.
- **CI loads the schema instead of `db:prepare`.** `db:prepare` also loads the seed data, and the demo data broke the tests. `db:schema:load` gives an empty test database.
- **`bundle config set --local without production`.** PostgreSQL is only for Heroku. With this setting you do not need PostgreSQL on your computer.
- **Heroku Basic dyno.** It does not sleep, so the app opens fast for the TAs.
- **Migrations run on every deploy.** The `release` line in the `Procfile` runs them, so I do not have to run them by hand.

## Known limitations

- There is no sign-up page. Accounts come from the seed data.
  In real use, people could log in with CUHK single sign-on.
  This demo does not connect to CUHK systems because of the course policy.
- There is no password reset.
- There are no email notifications.
- Students cannot upload photos.
- Only made-up data is used.

## Reused code

- [Bootstrap 5](https://getbootstrap.com) for the page style, loaded from a CDN.
- Ruby gems listed in the `Gemfile`, for example bcrypt, RSpec, Cucumber, Capybara, FactoryBot and SimpleCov.
- The Cucumber helpers (`features/support/paths.rb` and the web steps) and the CI workflow follow the style of the CSCI3100 course demos and homework.
- No shared baseline. This project was done alone from the start.

## AI acknowledgement

I used AI tools, as the course allows.

- Gemini helped me write the Phase 1 proposal.
- Claude (Anthropic):
   - Helped me create a step-by-step plan for the entire project before starting implementation.
   - Assisted with code generation, implementation, and tests, while I structured the code style and architecture using concepts and patterns from the course slides and homework.
   - Helped me debug and fix CI and deployment issues.
   - Assisted with terminal commands and CLI usage.
   - Helped me write the first draft of this README.
   - Created the voice-over for the demo video with a text-to-speech model.

I chose the features, created the files, ran all commands and tests, and made all commits and pull requests myself.