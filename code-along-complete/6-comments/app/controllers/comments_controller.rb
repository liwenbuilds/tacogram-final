class CommentsController < ApplicationController
  # Only members can comment.
  before_action(:require_login)

  def create
    # a comment needs something in it, and a post that exists
    if params["body"].present? && Post.find_by({ "id" => params["post_id"] })
      # start with a new Comment
      comment = Comment.new
      # the post and the words come from the form
      comment["post_id"] = params["post_id"]
      comment["body"] = params["body"]
      # the user is whoever is logged in, read from the session, never from the
      # form, so nobody can comment as someone else
      comment["user_id"] = @current_user["id"]
      # save the Comment row
      comment.save
    end
    # redirect the user back to the feed
    redirect_to("/posts")
  end
end
