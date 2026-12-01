class DigestsController < ApplicationController
  # Only members can ask for a digest: every one costs money.
  before_action(:require_login)

  def show
    # find all Post rows
    posts = Post.all
    # build one prompt: what we want, then every post's body
    prompt = "Summarize what people are posting on Tacostagram in two or three sentences.\n\n"
    for post in posts
      prompt = prompt + post["body"].to_s + "\n"
    end
    # ask the model; the answer is text, or nil when no answer came
    @digest = LanguageModel.ask(prompt)
    # render digests/show view
    render({ :template => "digests/show" })
  end
end
