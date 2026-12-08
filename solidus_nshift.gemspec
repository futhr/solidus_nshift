# frozen_string_literal: true

require_relative "lib/solidus_nshift/version"

Gem::Specification.new do |spec|
  spec.name = "solidus_nshift"
  spec.version = SolidusNshift::VERSION
  spec.authors = ["Tobias Bohwalli and contributors"]
  spec.email = ["hi@futhr.io"]

  spec.summary = "nShift checkout and fulfillment integration for Solidus"
  spec.description = "A Solidus-native nShift adapter for checkout options, service points, Delivery booking, labels, tracking, and reconciliation."
  spec.homepage = "https://github.com/futhr/solidus_nshift"
  spec.license = "BSD-3-Clause"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "#{spec.homepage}/tree/main"
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "#{spec.homepage}/issues"
  spec.metadata["documentation_uri"] = "https://www.rubydoc.info/gems/solidus_nshift"
  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.required_ruby_version = Gem::Requirement.new(">= 3.2")

  files = Dir.chdir(__dir__) do
    Dir.glob("{app,config,db,docs,lib}/**/*").select { |path| File.file?(path) }
  end
  spec.files = files + %w[CHANGELOG.md CONTRIBUTING.md LICENSE.md README.md SECURITY.md]
  spec.require_paths = ["lib"]

  # Keep the patched releases available in each supported Solidus series.
  spec.add_dependency "solidus_core", ">= 4.6.6", "< 5",
    "!= 4.7.0", "!= 4.7.1", "!= 4.7.2", "!= 4.7.3", "!= 4.8.0", "!= 4.8.1"
  spec.add_dependency "activerecord", ">= 7.2", "< 8.2"
  spec.add_dependency "solidus_support", ">= 0.15", "< 1"
  spec.add_dependency "net-http", "~> 0.10"
  # Solidus 4.8 still requires kaminari/activerecord when booting core.
  spec.add_dependency "kaminari-activerecord", "~> 1.2"

  spec.add_development_dependency "solidus_dev_support", "~> 2.12"
  spec.add_development_dependency "rspec", "~> 3.13"
  spec.add_development_dependency "rubocop-rake", "~> 0.7"
  spec.add_development_dependency "rubocop-rails-omakase", "~> 1.1"
  spec.add_development_dependency "simplecov-lcov", "~> 0.9"
  spec.add_development_dependency "webmock", "~> 3.32"
end
