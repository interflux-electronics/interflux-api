ENV['RAILS_ENV'] ||= 'test'
require File.expand_path('../config/environment', __dir__)
require 'rails/test_help'

module ActiveSupport
  class TestCase
    # Make all fixtures available to every test
    fixtures :all

    # Generate a valid JWT token for an admin user
    def admin_auth_token
      # payload = { user_id: user.id, exp: 1.hour.from_now.to_i }
      # JWT.encode(payload, Rails.application.secret_key_base)
    end

    # Return the HTTP headers a logged in admin would be sending
    def admin_header
      {
        Authorization: admin_auth_token,
        'Content-Type': 'application/vnd.api+json'
      }
    end

    def public_header
      {
        'Content-Type': 'application/vnd.api+json'
      }
    end
  end
end
