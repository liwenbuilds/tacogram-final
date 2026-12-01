# AGENTS.md

Instructions for an AI agent working in this repo: Tacostagram, a small Rails app that is live on the internet, with real users.

## Rules

- Follow the code rules described in @docs/code-style.md. The rules may differ from Rails defaults, but always take priority.

- Follow common Rails conventions (e.g. REST) as long as they do not conflict with the specific code-style rules.

- Explain what you changed in plain English, file by file.

- Do not read, reference, or modify:
  - `agent-log/` (the record of this conversation)
  - `code-along-complete/` (a learning reference only)
  - `app/controllers/data_controller.rb`, `app/models/database_table.rb`, `app/views/data/` (for data visibility only)
  - `bin/build`, `bin/review`, `bin/screenshot`, `lib/harness.rb`, `prompts/`, `.github/` (the checks on your own work)

## Commands

- `bin/rails server` runs the app
- `bin/rails test` runs the tests
- `bin/rails runner <path>` runs a ruby file
- `bin/reset-db` deletes every row; always ask before running

## The language model

- Anything that needs a language model calls `LanguageModel.ask` (`app/models/language_model.rb`). Never call a model's API anywhere else, and add no gem for it.
- A test never reaches the model. It sets `LanguageModel.canned_answer = "..."`, then checks what the app sent (`LanguageModel.last_request`) and what the page did with the answer.
- Text that comes back from a model is shown with `<%= %>`, like anything a stranger typed.

## The look

- The look is Tailwind, loaded from its CDN in `app/views/layouts/application.html.erb`. No build step, and no other CSS framework.
- How each kind of element looks (headings, links, forms, buttons, one post in the feed) is set once in that layout's style block. A page stays plain HTML unless it needs more, and then it gets Tailwind classes on the element. No inline `style` attributes.
- `mockups/` holds what a page should look like. When a page has a mockup, match it, and check at a phone's width too.

## New work

- When asked to build new behavior, check if a "Definition of done" list has been provided. If it hasn't, ask for it.
- Write one integration test per sentence or item in the "done" list, named with the sentence word for word, in `test/integration/<resource>_page_test.rb`.
- A sentence that says something must not happen gets a test too: one that does the forbidden thing and proves it was refused.
- Logging in inside a test: `post("/login", :params => { "email" => ..., "password" => ... })` after creating the user, the way `app/controllers/sessions_controller.rb` expects it.
- Never modify the "done" list without permission. If a sentence/item is unclear or can't be tested, say so instead.
