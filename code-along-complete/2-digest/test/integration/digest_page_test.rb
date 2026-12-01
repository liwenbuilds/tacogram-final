require "test_helper"

class DigestPageTest < ActionDispatch::IntegrationTest

  test "A visitor who is not logged in and opens the digest is sent to the login page." do
    get("/digest")

    assert_redirected_to("/login")
  end

  test "The digest page shows the summary the model wrote." do
    sign_up_and_log_in("Pat")
    LanguageModel.canned_answer = "Everyone is eating carnitas."

    get("/digest")

    assert_response(:success)
    assert_includes(response.body, "Everyone is eating carnitas.")
  end

  test "Every post's body is sent to the model." do
    sign_up_and_log_in("Pat")
    first_post = Post.new
    first_post["body"] = "Carnitas for days"
    first_post.save
    second_post = Post.new
    second_post["body"] = "Al pastor forever"
    second_post.save
    LanguageModel.canned_answer = "A summary."

    get("/digest")

    assert_includes(LanguageModel.last_request["prompt"], "Carnitas for days")
    assert_includes(LanguageModel.last_request["prompt"], "Al pastor forever")
  end

  test "When the model gives no answer, the page says the digest isn't available." do
    sign_up_and_log_in("Pat")
    LanguageModel.canned_answer = nil

    get("/digest")

    assert_response(:success)
    assert_includes(response.body, "The digest isn't available right now.")
  end

  test "The feed has a link to the digest." do
    get("/posts")

    assert_select("a[href='/digest']")
  end

  # Signs a user up through the app and logs them in, the way a person would.
  def sign_up_and_log_in(first_name)
    email = first_name.downcase + "@example.com"
    post("/users", :params => { "first_name" => first_name, "last_name" => "Tester", "email" => email, "password" => "secret123" })
    post("/login", :params => { "email" => email, "password" => "secret123" })
    return User.find_by({ "email" => email })
  end
end
