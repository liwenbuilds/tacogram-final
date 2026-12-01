# Putting the app on the internet

In a Codespace the app runs on a machine only you can reach. Deploying it means running it on a
machine that is always on, at an address anyone can open. These steps use
[Render](https://render.com), which rents you that machine and a database and runs the commands
you would otherwise run by hand. They work for any Rails app built like this one.

Three things change between your Codespace and production:

| | In the Codespace | In production |
|---|---|---|
| The database | SQLite, a file in `db/` | PostgreSQL, a server of its own |
| Secrets | none needed | environment variables, set on Render, never in the code |
| Errors | the code and the stack trace, in the browser | a plain error page; the details go to the log |

## Part 1: get the code ready

Three files. The finished versions are in `code-along-complete/1-deploy/`.

**1. `Gemfile`.** Move `sqlite3` into the development and test group, and add the PostgreSQL
gem for production:

```ruby
group :development, :test do
  gem "sqlite3", "~> 2.1"
  gem "debug", platforms: %i[ mri mingw x64_mingw ]
end

group :production do
  gem "pg"
end
```

Then, in the terminal:

    bundle install

That rewrites `Gemfile.lock`, the exact list of gems Render will install. If you ever do this
step on a Mac, also run `bundle lock --add-platform x86_64-linux`, the kind of machine Render uses.

**2. `config/database.yml`.** Replace the `production:` block at the bottom:

```yaml
production:
  adapter: postgresql
  url: <%= ENV["DATABASE_URL"] %>
  pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
```

The database's address, user name and password arrive in one environment variable. None of
them is in the code, so none of them is on GitHub.

**3. `config/environments/production.rb`.** Copy the finished file over yours:

    cp code-along-complete/1-deploy/config/environments/production.rb config/environments/production.rb

It is short enough to read. It serves the files in `public/`, requires HTTPS, sends the log to
standard out, and keeps uploaded files on the server's disk.

**4. Commit and push** all four files (`Gemfile`, `Gemfile.lock`, `config/database.yml`,
`config/environments/production.rb`) to `main`. Check that `bin/rails test` still passes first.

## Part 2: the database

1. Sign in at [dashboard.render.com](https://dashboard.render.com) with your GitHub account.
2. **New**, then **Postgres**. Give it a name, choose the region nearest you, choose the
   **Free** plan, and create it.
3. When its status is Available, find **Internal Database URL** on its page and copy it. It
   starts with `postgresql://` and has the password inside it, so treat it like a password.

## Part 3: the web service

1. **New**, then **Web Service**. Connect your GitHub account if asked, and give Render access
   to this one repository (a private repo works). Select it.
2. Fill in the settings:

   | Setting | Value |
   |---|---|
   | Language | Ruby |
   | Branch | `main` |
   | Region | the same region as the database |
   | Build Command | `bundle install && bin/rails db:migrate` |
   | Start Command | `bundle exec puma -C config/puma.rb` |
   | Instance Type | Free |

3. Under **Environment Variables**, add four:

   | Name | Value |
   |---|---|
   | `RAILS_ENV` | `production` |
   | `DATABASE_URL` | the Internal Database URL you copied |
   | `SECRET_KEY_BASE` | choose **Generate**; Rails signs the session cookie with it |
   | `BUNDLE_WITHOUT` | `development:test` |

4. Create the web service. Render now does what you would do on a new machine: copies the
   code from GitHub, runs the build command (installs the gems, creates the tables), then runs
   the start command. The log shows every step. The first build takes a few minutes.
5. When the log says the service is live, open the address at the top of the page
   (`https://your-name.onrender.com`). The tables are there and empty: sign up, and you are
   the first user in production.

From now on, every push to `main` deploys again by itself.

## When it doesn't work

Read the log from the bottom up; the first error is the one that matters.

| The log says | What happened |
|---|---|
| `Missing secret_key_base` | `SECRET_KEY_BASE` isn't set on the web service. |
| `Could not find gem 'pg'` or `pg is not part of the bundle` | `bundle install` wasn't run after the Gemfile changed, or `Gemfile.lock` wasn't committed. |
| `Your bundle only supports platforms [...]` | Run `bundle lock --add-platform x86_64-linux`, commit, push. |
| `could not connect to server` or `database "..." does not exist` | `DATABASE_URL` is missing or wrong, or the database is in a different region. |
| `sqlite3` errors in production | `RAILS_ENV` isn't `production`, or `config/database.yml` still has the old production block. |
| The page loads without the build ever failing, then shows "We're sorry, but something went wrong" | The app is running and hit an error. The reason is in the service's **Logs**, never in the browser. |

## What to know about the free plan

- The web service goes to sleep after a while with no visitors, and the next visitor waits
  up to a minute while it wakes. A paid instance doesn't sleep.
- The free database is deleted after about a month. Fine for a course, not for a product.
- Nothing is backed up. On a paid plan, turn backups on before you have users.
- **The server's disk is temporary.** Every deploy and every restart starts from a fresh copy of
  the code, so a file a user uploaded to the server's own disk is gone afterwards, while the
  row that points to it survives. Rows belong in the database; files belong in storage built
  for files, such as Amazon S3.
- Render's prices change; their pricing page is the place to check before you rely on a number.

## Who can do what

Once the app is live, three accounts can change or break it: GitHub (whoever can push to
`main` deploys), Render (whoever can sign in can read every secret and delete the database),
and the database itself (whoever has the URL can read every row). Turn on two-factor
authentication for the first two, share none of the three, and when someone leaves the team,
remove their access and replace the secrets they saw.
