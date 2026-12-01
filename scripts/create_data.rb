Like.destroy_all
Post.destroy_all
User.destroy_all

# Create users
#
# Passwords are stored as bcrypt hashes, never as typed. The plain-text rows
# from the old system were moved onto hashes, so Ben and Brian can log in.

ben = User.new
ben["first_name"] = "Ben"
ben["last_name"] = "Block"
ben["email"] = "ben@example.com"
ben["password"] = BCrypt::Password.create("tacos123")
ben.save

brian = User.new
brian["first_name"] = "Brian"
brian["last_name"] = "Uzzi"
brian["email"] = "brian@example.com"
brian["password"] = BCrypt::Password.create("password")
brian.save

puts "There are now #{User.all.count} users."

# Create posts, each one belonging to a user

posts = [
  [ben, "My first Tacostagram post!", "https://images.unsplash.com/photo-1607891715106-ba61a2951650?w=1200&auto=format&fit=crop"],
  [brian, "Yummmm!", "https://images.unsplash.com/photo-1511690078903-71dc5a49f5e3?w=1200&auto=format&fit=crop"],
  [ben, "Taco Tuesday, obviously.", "https://images.unsplash.com/photo-1508154048109-de555266b70a?w=1200&auto=format&fit=crop"],
  [brian, "Found a new spot near campus.", "https://images.unsplash.com/photo-1618414466256-4b62f39b5b30?w=1200&auto=format&fit=crop"]
]

for user, body, image in posts
  post = Post.new
  post["author"] = user["first_name"]
  post["body"] = body
  post["image"] = image
  post["user_id"] = user["id"]
  post.save
end

puts "There are now #{Post.all.count} Tacostagram posts."

# Create likes: Brian likes both of Ben's posts, Ben likes Brian's first

likes = [
  [brian, "My first Tacostagram post!"],
  [brian, "Taco Tuesday, obviously."],
  [ben, "Yummmm!"]
]

for user, body in likes
  like = Like.new
  like["post_id"] = Post.find_by({ "body" => body })["id"]
  like["user_id"] = user["id"]
  like.save
end

puts "There are now #{Like.all.count} likes."
