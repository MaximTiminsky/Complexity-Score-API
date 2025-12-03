ENV["RAILS_ENV"] ||= "test"
require File.expand_path("../config/environment", __dir__)
abort("The Rails environment is running in production!") if Rails.env.production?
require "rspec/rails"
require "webmock/rspec"
require "mock_redis"
require "sidekiq/testing"

# Sidekiq testing mode
Sidekiq::Testing.fake!

# Disable external requests except localhost
WebMock.disable_net_connect!(allow_localhost: true)

# RSpec configuration
RSpec.configure do |config|
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  # Include Rails routes helpers
  config.include Rails.application.routes.url_helpers
end
