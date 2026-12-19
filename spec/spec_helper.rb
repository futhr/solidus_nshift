# frozen_string_literal: true

if ENV["COVERAGE"] == "true"
  require "simplecov"
  require "simplecov-lcov"

  SimpleCov::Formatter::LcovFormatter.config.report_with_single_file = true
  SimpleCov.formatter = SimpleCov::Formatter::MultiFormatter.new([
    SimpleCov::Formatter::HTMLFormatter,
    SimpleCov::Formatter::LcovFormatter
  ])
  SimpleCov.start do
    enable_coverage :branch
    add_filter "/spec/"
    minimum_coverage line: 90, branch: 60
  end
end

RSpec.configure do |config|
  config.order = :random
  config.raise_errors_for_deprecations!
  config.filter_run_when_matching :focus unless ENV["CI"]
  config.example_status_persistence_file_path = "./spec/examples.txt"
end

require "webmock/rspec"

WebMock.disable_net_connect!
