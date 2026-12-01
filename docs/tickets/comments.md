# Comments on a post
As a Tacostagram member, I want to comment on a post, so I can ask where the taco is from or say it looks good.

## Definition of done

- Under each post, the feed shows the post's comments, oldest first, each with the first name of the member who wrote it.
- A logged-in member can add a comment to a post from a form under the post.
- A comment belongs to the logged-in user, taken from the session and never from the form.
- A visitor who is not logged in sees no comment form, cannot add a comment, and is sent to the login page.
- A comment with nothing in it is not saved.
- A comment is shown as text: HTML typed into it is never run as part of the page.
- Deleting a post deletes its comments.

## Notes

- This needs a new table, `comments`, with `post_id`, `user_id` and `body`: `bin/rails generate model Comment`, then `bin/rails db:migrate`.
- Likes work the same way and are already built: `app/controllers/likes_controller.rb`, the routes line, the forms in `app/views/posts/index.html.erb`, and `test/integration/likes_page_test.rb`.
- Comments stay out of `/posts.json` for now.
