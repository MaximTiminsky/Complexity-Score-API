require "rails_helper"
require "rswag/specs"

RSpec.configure do |config|
  config.openapi_root = Rails.root.join("swagger").to_s

  config.openapi_specs = {
    "v1/swagger.json" => {
      openapi: "3.0.1",
      info: {
        title: "Complexity Score API",
        version: "v1"
      },
      paths: {},
      servers: [
        { url: "http://localhost:3000", description: "Local server" }
      ]
    }
  }
end
