# tacogram-final

Tacostagram, ready to leave the building. Visitors sign up and log in, posts belong to the
people who made them, and the same posts come out as data for other programs. What's left is
everything around the app: putting it on the internet, checking each change before it gets
there, letting a phone read it, and adding one feature that calls an AI model.

## Getting started

1. On this repo's GitHub page, choose **Use this template**, then **Create a new repository**.
   Make the copy in your own account and choose **Private**.
2. On your copy, choose **Code**, then **Codespaces**, then **Create codespace on main**. The
   first start takes several minutes: it installs the gems, the agent CLIs and a browser for
   screenshots, creates the database with its rows, and opens this repo's ticket as issue #1.
3. In the terminal, start the app:

       bin/rails server

   Leave that terminal running; open a second one for everything else. When the Codespace
   offers to open port 3000 in the browser, take it (or find it later under **Ports**). The
   feed is the front page.
4. In the second terminal, start your agent once and log in, the way you usually do. The
   scripts below start the agent for you, and they need it to be logged in already.

Two users are in the table: `ben@example.com` (password `tacos123`) and `brian@example.com`
(password `password`). Sign up as yourself too.

## What's here

| | Where | Read |
|---|---|---|
| Putting the app on the internet | `config/`, the `Gemfile` | `docs/deploy.md` |
| A feature that calls an AI model | `app/models/language_model.rb` | `docs/digest.md` |
| The checks around every change | `bin/build`, `bin/review`, `prompts/`, `.github/` | below |
| A file attached to a post | `config/storage.yml` | `code-along-complete/4-attachment/` |
| The same posts on a phone | `/posts.json` | `code-along-complete/phone/App.js` |

## The checks around every change

An agent writes code quickly and is sometimes wrong. A line in `AGENTS.md` asks it to behave;
nothing in that file makes it. The pieces below don't ask. Each one is ordinary code that
runs the same way every time, wrapped around the part that doesn't.

**`bin/build 1`** builds one ticket. It reads issue #1, starts a branch, hands the issue to
your agent with the prompt in `prompts/build.md`, and then runs the tests itself. If they
fail, it hands the failure back, twice at most. Only a green run becomes a pull request. It
never merges.

**`bin/review 3`** reviews one pull request. It runs the checks that have one right answer:
the tests, whether an existing test was changed or deleted, whether the change touched the
rules themselves, whether anything added looks like a secret. It photographs the changed pages
at a laptop's width and a phone's. Then it starts a second agent, with no memory of the build,
gives it all of that with the five review questions in `prompts/review.md`, and posts the
result on the pull request. Afterwards it checks that the reviewer changed no files.

Both scripts use the agent you already use, logged in the way you already are; no key is
needed. The first run asks which one (`claude`, `codex`, `agy` or `gemini`) and remembers the
answer in `tmp/agent`. They are short Ruby files, written to be read: `bin/build`,
`bin/review`, and what they share in `lib/harness.rb`.

**Tests on every pull request.** `code-along-complete/5-ci/.github/workflows/test.yml` is a
file GitHub reads. With it at `.github/workflows/test.yml` in your repo, GitHub runs
`bin/rails test` on its own machine each time a pull request is opened or changed, and shows
the result on the pull request. To add it:

    mkdir -p .github/workflows
    cp code-along-complete/5-ci/.github/workflows/test.yml .github/workflows/test.yml

Commit it on a branch, push, and open a pull request; the check appears within a minute.

**Lock `main`** (optional). The check reports; it doesn't stop anyone. A red pull request can
still be merged, and anyone who can push can skip the pull request entirely and push straight
to `main`, which on a deployed app means straight to production. A ruleset turns both into
rules. On GitHub, **Settings**, **Rules**, **Rulesets**, **New ruleset**, **New branch
ruleset**:

- Name it `main`, set **Enforcement status** to **Active**, and under **Target branches**
  choose **Include default branch**.
- Tick **Require a pull request before merging**: nobody pushes straight to `main`.
- Tick **Require status checks to pass**, and add the check named `test`: a red pull request
  can't be merged.
- Leave the bypass list empty, so the rule holds for you too.

Add the workflow file first and let it run once, so GitHub knows the check's name. After this,
every change, yours included, goes through a pull request. On a private repo in a personal
account, GitHub enforces rulesets only with GitHub Pro, which is free with the GitHub Student
Developer Pack; without it the ruleset is saved but shows as not enforced.

**A hook** makes one of the agent's own turns end with a check. This one, for Claude Code, runs
the tests every time the agent says it is finished and sends it back to work if they fail. It
goes in `.claude/settings.json`, inside `"hooks"`, next to the one already there:

```json
"Stop": [
  { "hooks": [ { "type": "command", "command": "cd \"$CLAUDE_PROJECT_DIR\" && bin/rails test >&2 || exit 2" } ] }
]
```

Other agents have their own hook files (`.codex/`, `.agents/hooks.json`, `.gemini/settings.json`).
A hook guarantees the tests pass. It can't tell you whether the agent got there by fixing the
code or by changing the test, which is why a review comes next, and why a changed test is the
first thing a review reads.

## The ticket

Issue #1, "Newest posts first", is in your copy's **Issues** tab. If it isn't, `bin/ticket`
makes it. Try `bin/build 1`, read the pull request it opens, then `bin/review` with the pull
request's number.

## Catching up

`code-along-complete/` has finished files, at the same paths they have in the app. See its
README.

## One more ticket, if you want it

`docs/tickets/comments.md` is a second, larger ticket: comments on a post. It needs a new
table, a controller and a form. It is not opened as an issue for you. To build it, open it
and hand its number to the script:

    gh issue create --title "Comments on a post" --body-file docs/tickets/comments.md
    bin/build 5

Use the number `gh` prints in place of 5. Review the pull request the way you reviewed the
first one; a finished version to compare against is in `code-along-complete/6-comments/`.

## The data

`scripts/create_data.rb` creates the rows. Change it and run it again any time:

    bin/rails runner scripts/create_data.rb

It deletes the likes, posts and users first, so it always ends with exactly the
rows in the file. `bin/rails runner scripts/show_data.rb` prints every table in the terminal,
and `/data` shows them in the browser (in a Codespace only, never on the live site).

The tables:

- `users`: `first_name`, `last_name`, `email`, `password` (a bcrypt hash), `password_digest` (unused)
- `posts`: `author`, `body`, `image`, `user_id`
- `likes`: `post_id`, `user_id`
