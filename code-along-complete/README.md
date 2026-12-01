# Finished files

Each folder holds finished files at the same paths they have in the app, so you can open
yours and the finished one side by side, or copy a file over yours to catch up. Every folder
starts from the app as this repo ships it; they don't build on each other, except where noted.

| Folder | What it finishes |
|---|---|
| `1-deploy/` | The three changes that get the app ready for production: PostgreSQL in the `Gemfile` (with its `Gemfile.lock`), the production block of `config/database.yml`, and `config/environments/production.rb`. Steps in `docs/deploy.md`. |
| `2-digest/` | A digest of the feed written by an AI model, at `/digest`, in its first version: the posts and the request go to the model as one string. Needs a key to answer; see `docs/digest.md`. |
| `3-digest-wrapped/` | The same digest with code around the model: instructions kept apart from the posts, limits on what goes in and what comes out, a limit on how often. Lay it over `2-digest/`. |
| `4-attachment/` | A post can carry an uploaded photo. If you already ran `bin/rails active_storage:install`, skip this folder's `db/` and keep your own migration. Otherwise copy everything, then `bin/rails db:migrate`. |
| `5-ci/` | The file that makes GitHub run the tests on every pull request. It goes at `.github/workflows/test.yml`. |
| `6-comments/` | Comments on a post: the finished version of the optional ticket in `docs/tickets/comments.md`. Copy everything, then `bin/rails db:migrate`. Its feed page, routes and posts controller start from the app as shipped, so if yours already has the digest or the uploaded photo, add this folder's comment lines to your files by hand. |
| `phone/` | A phone app that reads `/posts.json`. Not part of the Rails app: its one file is pasted into a project at snack.expo.dev. |
