Build GitHub issue #{{number}} in this repo.

# {{title}}

{{body}}

Follow AGENTS.md. Write one integration test for each sentence in the definition of done, named with the sentence word for word, then build the behavior until `bin/rails test` passes.

When the tests pass, write a commit message for your change to `tmp/commit-message.txt`: a first line under 60 characters that says what changed, ending with (#{{number}}), a blank line, then two to four lines on what changed and why. Someone should be able to tell what happened without opening the diff.

Stay inside this issue: change nothing it doesn't ask for. Do not commit, push, switch branches or open a pull request; that is done for you afterwards. Nobody is here to answer questions, so if something in the issue is unclear or can't be tested, say so in your last message and build the rest.
