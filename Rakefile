# frozen_string_literal: true

require "bundler/gem_tasks"
require "rake/clean"
require "rspec/core/rake_task"
require "spree/testing_support/extension_rake"

ENV["DUMMY_PATH"] = File.expand_path(ENV.fetch("DUMMY_PATH", "spec/dummy"), __dir__)
ENV["LIB_NAME"] = "solidus_nshift"
CLOBBER.include ENV.fetch("DUMMY_PATH")

namespace :extension do
  directory ENV.fetch("DUMMY_PATH") do
    Rake::Task["extension:test_app"].invoke
  end

  RSpec::Core::RakeTask.new(specs: ENV.fetch("DUMMY_PATH")) do |task|
    if ENV["TEST_RESULTS_PATH"]
      task.rspec_opts = ["--format", "progress", "--format", "RspecJunitFormatter", "--out", ENV.fetch("TEST_RESULTS_PATH")]
    end
  end
end

Rake::Task["extension:test_app"].enhance do
  cd __dir__
  # The upstream dummy generator omits the legacy backend's asset entrypoints.
  manifest = File.expand_path("spec/dummy/app/assets/config/manifest.js", __dir__)
  if File.exist?(manifest) && SolidusSupport.backend_available?
    contents = File.read(manifest)
    %w[spree/backend/all.js spree/backend/all.css].each do |asset|
      directive = "//= link #{asset}"
      File.open(manifest, "a") { |file| file.puts(directive) } unless contents.include?(directive)
    end
  end
end

# solidus_core's dummy-app task still calls the Rails.env= writer removed in
# Rails 7.2. Keep the compatibility shim scoped to development rake tasks.
unless Rails.respond_to?(:env=)
  Rails.define_singleton_method(:env=) do |environment|
    ENV["RAILS_ENV"] = environment.to_s
    remove_instance_variable(:@_env) if instance_variable_defined?(:@_env)
  end
end

task default: "extension:specs"
