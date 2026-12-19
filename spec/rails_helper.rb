# frozen_string_literal: true

ENV["RAILS_ENV"] ||= "test"
ENV["SOLIDUS_PREFERENCES_MASTER_KEY"] ||= "0" * 32

require "spec_helper"
require File.expand_path("dummy/config/environment", __dir__)
require "rspec/rails"
require "database_cleaner/active_record"
require "ffaker"
require "spree/testing_support/authorization_helpers"
require "spree/testing_support/controller_requests"
require "spree/testing_support/factory_bot"
require "spree/testing_support/preferences"
require "spree/testing_support/url_helpers"
require "solidus_nshift/engine" unless defined?(SolidusNshift::Engine)

unless ActiveRecord::Base.connection.data_source_exists?("spree_stores")
  ActiveRecord::Schema.verbose = false
  load Rails.root.join("db/schema.rb")
end

Spree::TestingSupport::FactoryBot.add_paths_and_load!
Dir[File.expand_path("support/**/*.rb", __dir__)].sort.each { |path| require path }

RSpec.configure do |config|
  config.infer_spec_type_from_file_location!
  config.use_transactional_fixtures = false
  config.include FactoryBot::Syntax::Methods
  config.include Spree::TestingSupport::ControllerRequests, type: :controller
  config.include Spree::TestingSupport::Preferences
  config.include Spree::TestingSupport::UrlHelpers
  config.include ActiveJob::TestHelper

  cleaner = DatabaseCleaner[:active_record]
  config.before(:suite) { cleaner.clean_with(:truncation) }
  config.around do |example|
    # Separate database connections and after-commit hooks need real commits.
    committed = example.metadata[:concurrency] || example.metadata[:committed] || example.metadata[:js]
    cleaner.strategy = committed ? :truncation : :transaction
    cleaner.cleaning { example.run }
  end
  config.after(:suite) { Rails.autoloaders.main.eager_load }

  config.before do
    ActiveJob::Base.queue_adapter = :test
    SolidusNshift.reset_configuration!
    SolidusNshift.configuration.cache = SolidusNshift::MemoryCache.new(clock: SolidusNshift.configuration.clock)
  end
end
