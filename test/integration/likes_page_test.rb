require "test_helper"

class LikesPageTest < ActionDispatch::IntegrationTest

  test "A member can like a post, and the feed shows how many likes the post has." do
    pat = sign_up_and_log_in("Pat")
    taco_post = create_post(pat, "Carnitas for days")

    get("/posts")
    assert_includes(response.body, "0 likes")

    post("/likes", :params => { "post_id" => taco_post["id"] })
    follow_redirect!

    assert_equal(1, Like.where({ "post_id" => taco_post["id"], "user_id" => pat["id"] }).count)
    assert_includes(response.body, "1 like")
  end

  test "A member can like a post only once." do
    pat = sign_up_and_log_in("Pat")
    taco_post = create_post(pat, "Carnitas for days")

    post("/likes", :params => { "post_id" => taco_post["id"] })
    post("/likes", :params => { "post_id" => taco_post["id"] })

    assert_equal(1, Like.where({ "post_id" => taco_post["id"] }).count)
  end

  test "A like belongs to the logged-in user, taken from the session and never from the form." do
    pat = sign_up_and_log_in("Pat")
    sam = create_user("Sam")
    taco_post = create_post(sam, "Al pastor forever")

    # the form smuggles in someone else's id; it must be ignored
    post("/likes", :params => { "post_id" => taco_post["id"], "user_id" => sam["id"] })

    like = Like.find_by({ "post_id" => taco_post["id"] })
    assert_equal(pat["id"], like["user_id"])
  end

  test "A visitor who is not logged in cannot like a post, and is sent to the login page." do
    sam = create_user("Sam")
    taco_post = create_post(sam, "Al pastor forever")

    post("/likes", :params => { "post_id" => taco_post["id"] })

    assert_equal(0, Like.count)
    assert_redirected_to("/login")
  end

  test "A member who liked a post sees an Unlike button, and can take the like back." do
    pat = sign_up_and_log_in("Pat")
    taco_post = create_post(pat, "Carnitas for days")
    post("/likes", :params => { "post_id" => taco_post["id"] })
    like = Like.find_by({ "post_id" => taco_post["id"] })

    get("/posts")
    assert_select("form[action='/likes/#{like["id"]}'] button", "Unlike")

    delete("/likes/#{like["id"]}")

    assert_equal(0, Like.count)
  end

  test "A member cannot take back another member's like." do
    sam = sign_up_and_log_in("Sam")
    taco_post = create_post(sam, "Al pastor forever")
    post("/likes", :params => { "post_id" => taco_post["id"] })
    sams_like = Like.find_by({ "post_id" => taco_post["id"] })
    get("/logout")

    sign_up_and_log_in("Pat")
    delete("/likes/#{sams_like["id"]}")

    assert_equal(1, Like.count)
  end

  test "Nobody can like a post that does not exist." do
    sign_up_and_log_in("Pat")

    post("/likes", :params => { "post_id" => 999999 })

    assert_equal(0, Like.count)
  end

  test "Deleting a post deletes its likes." do
    pat = sign_up_and_log_in("Pat")
    taco_post = create_post(pat, "Carnitas for days")
    post("/likes", :params => { "post_id" => taco_post["id"] })

    delete("/posts/#{taco_post["id"]}")

    assert_equal(0, Like.count)
  end

  test "/posts.json gives each post's number of likes." do
    pat = sign_up_and_log_in("Pat")
    taco_post = create_post(pat, "Carnitas for days")
    post("/likes", :params => { "post_id" => taco_post["id"] })

    get("/posts.json")

    posts = JSON.parse(response.body)
    assert_equal(1, posts[0]["likes"])
    assert_equal("Carnitas for days", posts[0]["body"])
  end

  private

  def create_post(user, body)
    taco_post = Post.new
    taco_post["body"] = body
    taco_post["user_id"] = user["id"]
    taco_post.save
    taco_post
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
