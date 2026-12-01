You are reviewing pull request #{{number}} in this repo: "{{title}}". You did not write it. Review only: do not change, create or delete any file, and do not commit.

Read the change with `git diff {{base}}...HEAD`, and read whole files where the diff alone isn't enough. AGENTS.md and docs/code-style.md are the rules the change was supposed to follow.

The issue it was built from:

{{issue}}

Checks that were already run, with their results. Treat them as facts, and explain any that say FAIL or LOOK:

{{checks}}

{{pictures}}

Answer these five questions, in this order, under these headings. A sentence or two each, with the file and line when you point at something.

1. Does the change do what the issue says? Go through the definition of done one sentence at a time.
2. Does the commit message tell you what changed, without opening the diff?
3. Does it follow the pattern? The right actions in the right controller, forms posting to the resource's path, the code style.
4. Is there a test for every sentence in the issue, named with the sentence, and does each test really check its sentence? A test that would pass even if the sentence were false does not count. If an existing test was changed or deleted, say whether the change was right.
5. Would you merge it? Answer "Merge" or "Don't merge yet", then what you would ask for.

After the five, one more heading, "What a person should look at": anything you could not check from the code and the pictures, and anything in the pictures that looks wrong on the phone-width page.
