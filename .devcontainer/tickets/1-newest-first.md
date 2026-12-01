# Newest posts first
As a Tacostagram user, I want the newest post at the top of the feed, with the date it was posted, so I see what's new without scrolling to the bottom.

## Definition of done

- The feed at /posts lists the posts newest first.
- Each post on the feed shows the date it was posted, written like "December 1, 2026".
- The posts at /posts.json come newest first too.

## Notes

- Every row in the `posts` table already has a `created_at` time; nothing in the database changes.
- `Post.order({ "created_at" => "desc" })` sorts newest first.
- The action is `index` in `app/controllers/posts_controller.rb`; the page is `app/views/posts/index.html.erb`.
