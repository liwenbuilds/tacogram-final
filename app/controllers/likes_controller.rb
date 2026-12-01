class LikesController < ApplicationController
  # Only members can like a post or take a like back.
  before_action(:require_login)

  def create
    # look for a like this user already gave this post
    like = Like.find_by({ "post_id" => params["post_id"], "user_id" => @current_user["id"] })
    # a member likes a post once: only make a new row if there isn't one,
    # and only for a post that exists
    if like.nil? && Post.find_by({ "id" => params["post_id"] })
      # start with a new Like
      like = Like.new
      # the post comes from the form
      like["post_id"] = params["post_id"]
      # the user is whoever is logged in, read from the session, never from the
      # form, so nobody can like as someone else
      like["user_id"] = @current_user["id"]
      # save the Like row
      like.save
    end
    # redirect the user back to the feed
    redirect_to("/posts")
  end

  def destroy
    # find the Like whose id is in the address, but only among the logged-in
    # user's own likes, so nobody can remove someone else's by guessing an id
    like = Like.find_by({ "id" => params["id"], "user_id" => @current_user["id"] })
    # destroy the Like row, if it is theirs
    if like
      like.destroy
    end
    # redirect the user back to the feed
    redirect_to("/posts")
  end
end
