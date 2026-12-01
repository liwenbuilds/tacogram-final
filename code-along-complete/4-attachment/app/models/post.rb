class Post < ApplicationRecord
  # connects to posts table

  # A post can have one file attached, called uploaded_image. The file itself is
  # kept in storage (config/storage.yml); the database keeps a row that points to it.
  has_one_attached(:uploaded_image)
end
