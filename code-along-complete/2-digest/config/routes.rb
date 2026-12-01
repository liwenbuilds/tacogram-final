Rails.application.routes.draw do
  # get("/things", { :controller => "things", :action => "index" })

  # The feed is the front page.
  get("/", { :controller => "posts", :action => "index" })

  # Every table and its rows, for whoever is building the app. Never on the
  # live site: it would show every member's email to anyone who asked.
  if !Rails.env.production?
    get("/data", { :controller => "data", :action => "show" })
  end

  # One line, seven routes: index, show, new, create, edit, update, destroy.
  resources("posts")
  resources("likes")
  resources("users")

  # The digest is one page with nothing to list, create or delete, so it gets one route.
  get("/digest", { :controller => "digests", :action => "show" })

  # Logging in and out break the pattern on purpose: there is no sessions table, and
  # /login reads better than /sessions/new. Three routes, written out.
  get("/login", { :controller => "sessions", :action => "new" })
  post("/login", { :controller => "sessions", :action => "create" })
  get("/logout", { :controller => "sessions", :action => "destroy" })
end
