source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.3.6"

# Rails
gem "rails", "~> 8.0.0"

# Database
gem "pg", "~> 1.5"

# Web server
gem "puma", "~> 6.4"

# Asset pipeline
gem "propshaft"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "tailwindcss-rails"

# Background jobs
gem "sidekiq", "~> 7.2"
gem "sidekiq-scheduler", "~> 5.0"

# Redis
gem "redis", "~> 5.0"

# API
gem "graphql", "~> 2.2"
gem "rack-cors"
gem "jbuilder"

# Documentation
gem "rswag-api"
gem "rswag-ui"

# Authentication & Authorization
gem "devise", "~> 4.9"
gem "pundit", "~> 2.3"

# Audit trail & soft deletes
# gem "paper_trail", "~> 15.1"  # TODO: Re-enable when Rails 8 compatible version is released
gem "discard", "~> 1.3"

# Type checking
gem "sorbet-runtime"

# View components
gem "view_component", "~> 3.9"

# Environment variables
gem "dotenv-rails", groups: [:development, :test]

# Code quality
gem "rubocop", require: false
gem "rubocop-rails", require: false
gem "rubocop-performance", require: false
gem "rubocop-rspec", require: false

group :development, :test do
  gem "debug"
  gem "rspec-rails", "~> 6.1"
  gem "factory_bot_rails"
  gem "faker"
  gem "sorbet"
  gem "tapioca", require: false
  gem "spoom", require: false
end

group :development do
  gem "web-console"
  gem "annotate"
  gem "bullet"
  gem "better_errors"
  gem "binding_of_caller"
end

group :test do
  gem "rswag-specs"
  gem "capybara"
  gem "selenium-webdriver"
  gem "webdrivers"
  gem "shoulda-matchers"
  gem "simplecov", require: false
  gem "database_cleaner-active_record"
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[mingw mswin x64_mingw jruby]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false
