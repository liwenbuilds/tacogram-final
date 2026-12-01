require "active_support/core_ext/integer/time"

# How the app behaves when real users reach it. Compare config/environments/development.rb.
Rails.application.configure do
  # Code is loaded once, when the server starts. A change means a new deploy.
  config.enable_reloading = false
  config.eager_load = true

  # A visitor who hits an error sees public/500.html, never the code and the
  # stack trace that development shows.
  config.consider_all_requests_local = false
  config.action_controller.perform_caching = true

  # The app serves the files in public/ itself (the error pages, the icons).
  config.public_file_server.enabled = true

  # Every request arrives over HTTPS. The host holds the certificate, turns
  # away plain http://, and passes the request along; this tells the app to
  # trust that, to send the session cookie only over HTTPS, and to tell
  # browsers never to try this site without it.
  config.assume_ssl = true
  config.force_ssl = true

  # The log goes to standard out, where the host collects it. Passwords and
  # other filtered parameters show as [FILTERED] (config/initializers/filter_parameter_logging.rb).
  config.log_level = :info
  config.log_tags = [ :request_id ]
  config.logger = ActiveSupport::TaggedLogging.new(ActiveSupport::Logger.new(STDOUT))

  # Uploaded files are kept on the server's own disk (see config/storage.yml).
  config.active_storage.service = :local

  config.i18n.fallbacks = true
  config.active_support.report_deprecations = false
  config.active_record.dump_schema_after_migration = false
end
