# frozen_string_literal: true

source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

if ENV["SOLIDUS_BRANCH"]
  gem "solidus", github: "solidusio/solidus", branch: ENV.fetch("SOLIDUS_BRANCH")
else
  gem "solidus", "~> #{ENV.fetch("SOLIDUS_VERSION", "4.8")}.0"
end

rails_series = ENV.fetch("RAILS_VERSION", "8.1")
rails_requirement = (rails_series.count(".") == 1) ? "~> #{rails_series}.0" : "~> #{rails_series}"
rails_requirements = [rails_requirement]
rails_minimum = {"7.2" => "7.2.4", "8.0" => "8.0.5.2", "8.1" => "8.1.4.1"}[rails_series]
rails_requirements << ">= #{rails_minimum}" if rails_minimum
gem "rails", *rails_requirements

case ENV.fetch("DB", "sqlite")
when "postgresql" then gem "pg", "~> 1.7", force_ruby_platform: true
when "mysql" then gem "mysql2"
else
  gem "sqlite3", "~> 2.0"
end

gem "csv" if RUBY_VERSION >= "3.4"

gem "image_processing", ">= 2.0.3", "< 3"

group :development, :test do
  gem "database_cleaner-active_record", "~> 2.0"
  gem "factory_bot_rails", "~> 6.0"
  gem "ffaker", "~> 2.13"
  gem "puma", "~> 8.1", ">= 8.1.2"
  gem "rspec-rails", ">= 6", "< 9"
  gem "rspec_junit_formatter", "~> 0.6"
  gem "simplecov", "~> 0.22"
  gem "standard", "~> 1.57"
end

gemspec
