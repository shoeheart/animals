require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Things
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    # Autoload paths for dual-mode architecture
    config.autoload_paths << Rails.root.join("app/services")
    config.autoload_paths << Rails.root.join("app/components")

    # API configuration
    config.api_only = false # We serve both web (Hotwire) and API

    # Time zone
    config.time_zone = "Central Time (US & Canada)"

    # ActiveJob configuration for Sidekiq
    config.active_job.queue_adapter = :sidekiq

    # Generators configuration
    config.generators do |g|
      g.test_framework :rspec,
        fixtures: false,
        view_specs: false,
        helper_specs: false,
        routing_specs: false
      g.factory_bot suffix: "factory"
      g.orm :active_record, primary_key_type: :uuid
    end
  end
end
