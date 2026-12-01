require "test_helper"

class CommentsPageTest < ActionDispatch::IntegrationTest

  test "Under each post, the feed shows the post's comments, oldest first, each with the first name of the member who wrote it." do
    pat = create_user("Pat")
    sam = create_user("Sam")
    taco_post = create_post(pat, "Carnitas for days")
    create_comment(taco_post, sam, "Where is this?", 2.hours.ago)
    create_comment(taco_post, pat, "Corner of Clark and Lake", 1.hour.ago)

    get("/posts")

    assert_includes(response.body, "Where is this?")
    assert_includes(response.body, "Corner of Clark and Lake")
    assert_operator(response.body.index("Where is this?"), :<, response.body.index("Corner of Clark and Lake"))
    assert_select("p b", "Sam")
  end

  test "A logged-in member can add a comment to a post from a form under the post." do
    pat = sign_up_and_log_in("Pat")
    taco_post = create_post(pat, "Carnitas for days")

    get("/posts")
    assert_select("form[action='/comments'] input[name=post_id][value='#{taco_post["id"]}']")
    assert_select("form[action='/comments'] input[name=body]")

    post("/comments", :params => { "post_id" => taco_post["id"], "body" => "Looks great" })
    follow_redirect!

    assert_includes(response.body, "Looks great")
  end

  test "A comment belongs to the logged-in user, taken from the session and never from the form." do
    pat = sign_up_and_log_in("Pat")
    sam = create_user("Sam")
    taco_post = create_post(sam, "Al pastor forever")

    # the form smuggles in someone else's id; it must be ignored
    post("/comments", :params => { "post_id" => taco_post["id"], "body" => "Looks great", "user_id" => sam["id"] })

    comment = Comment.find_by({ "body" => "Looks great" })
    assert_equal(pat["id"], comment["user_id"])
  end

  test "A visitor who is not logged in sees no comment form, cannot add a comment, and is sent to the login page." do
    sam = create_user("Sam")
    taco_post = create_post(sam, "Al pastor forever")

    get("/posts")
    assert_select("form[action='/comments']", 0)

    post("/comments", :params => { "post_id" => taco_post["id"], "body" => "Sneaky" })

    assert_equal(0, Comment.count)
    assert_redirected_to("/login")
  end

  test "A comment with nothing in it is not saved." do
    pat = sign_up_and_log_in("Pat")
    taco_post = create_post(pat, "Carnitas for days")

    post("/comments", :params => { "post_id" => taco_post["id"], "body" => "" })

    assert_equal(0, Comment.count)
  end

  test "A comment is shown as text: HTML typed into it is never run as part of the page." do
    pat = sign_up_and_log_in("Pat")
    taco_post = create_post(pat, "Carnitas for days")

    post("/comments", :params => { "post_id" => taco_post["id"], "body" => "<script>alert('hi')</script>" })
    follow_redirect!

    assert_includes(response.body, "&lt;script&gt;")
    assert_not_includes(response.body, "<script>alert('hi')</script>")
  end

  test "Deleting a post deletes its comments." do
    pat = sign_up_and_log_in("Pat")
    taco_post = create_post(pat, "Carnitas for days")
    post("/comments", :params => { "post_id" => taco_post["id"], "body" => "Looks great" })

    delete("/posts/#{taco_post["id"]}")

    assert_equal(0, Comment.count)
  end

  private

  def create_post(user, body)
    taco_post = Post.new
    taco_post["body"] = body
    taco_post["user_id"] = user["id"]
    taco_post.save
    taco_post
  end

  def create_comment(taco_post, user, body, created_at)
    comment = Comment.new
    comment["post_id"] = taco_post["id"]
    comment["user_id"] = user["id"]
    comment["body"] = body
    comment["created_at"] = created_at
    comment.save
    comment
  end

  # Builds a User the way users_controller#create does, with a known password.
  def create_user(first_name)
    user = User.new
    user["first_name"] = first_name
    user["last_name"] = "Tester"
    user["email"] = "#{first_name.downcase}@example.com"
    user["password"] = BCrypt::Password.create("password")
    user.save
    user
  end

  def sign_up_and_log_in(first_name)
    user = create_user(first_name)
    post("/login", :params => { "email" => user["email"], "password" => "password" })
    user
  end

end
