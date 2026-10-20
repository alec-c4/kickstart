# frozen_string_literal: true

# Shared bootstrap for every template entrypoint (api.rb, *_tailwind.rb,
# inertia_*.rb). `apply`ed right after add_template_repository_to_source_path,
# so it must not depend on __FILE__ (the entrypoint owns that).
#
# Single source of truth for version requirements + helper functions that used
# to be copy-pasted into each entrypoint (and had already drifted apart).

# Minimum supported versions. RUBY mirrors Rails 8.1's own floor.
RAILS_REQUIREMENT = ">= 8.1.0"
RUBY_REQUIREMENT = ">= 3.2.0"

def assert_minimum_rails_version
  requirement = Gem::Requirement.new(RAILS_REQUIREMENT)
  rails_version = Gem::Version.new(Rails::VERSION::STRING)
  return if requirement.satisfied_by?(rails_version)

  prompt = "This template requires Rails #{RAILS_REQUIREMENT}. " \
           "You are using #{rails_version}. Continue anyway?"
  exit 1 if no?(prompt)
end

def assert_minimum_ruby_version
  requirement = Gem::Requirement.new(RUBY_REQUIREMENT)
  ruby_version = Gem::Version.new(RUBY_VERSION)
  return if requirement.satisfied_by?(ruby_version)

  prompt = "This template requires Ruby #{RUBY_REQUIREMENT}. " \
           "You are using #{ruby_version}. Continue anyway?"
  exit 1 if no?(prompt)
end

# Reads the original (pre-template) Gemfile so generated Gemfiles can pin the
# same version Rails picked for a gem: `gem "puma"<%= gemfile_requirement("puma") %>`.
def gemfile_requirement(name)
  @original_gemfile ||= IO.read("Gemfile")
  req = @original_gemfile[/gem\s+['"]#{name}['"]\s*(,[><~= \t\d.\w'"]*)?.*$/, 1]
  req && req.tr("'", %(")).strip.sub(/^,\s*"/, ', "')
end

# Layers variant file trees onto source_paths, lowest priority first:
#   variants/shared  <  variants/{classic,inertia}_shared  <  variants/<variant_name>
# The middle tier depends on the variant family — classic Rails templates share
# variants/classic_shared, Inertia templates share variants/inertia_shared, and
# api has no middle tier at all. Mixing these up makes copy_file/directory calls
# silently resolve to the wrong family's file (or fail to find an Inertia-only
# file like config/vite.json), so keep this mapping in sync with variants/*.
# add_template_repository_to_source_path has already unshifted the template root
# (a tmpdir for remote runs, the local dir otherwise) as source_paths.first.
def set_variant_source_path(variant_name = nil)
  template_root = source_paths.first

  shared_path = File.join(template_root, "variants", "shared")
  source_paths.unshift(shared_path) if File.directory?(shared_path)

  family_shared_dir =
    case variant_name
    when /\Ainertia_/ then "inertia_shared"
    when "api" then nil
    else "classic_shared"
    end

  if family_shared_dir
    family_shared_path = File.join(template_root, "variants", family_shared_dir)
    source_paths.unshift(family_shared_path) if File.directory?(family_shared_path)
  end

  return unless variant_name

  variant_path = File.join(template_root, "variants", variant_name)
  source_paths.unshift(variant_path) if File.directory?(variant_path)
end

def show_post_install_message
  say "\n
  #########################################################################################

  Rails application '#{app_name}' created successfully!

  Next steps:
  $ cd #{app_name}
  $ bundle install
  $ rails db:create db:migrate
  $ rails parallel:create  # Creates parallel test databases (ignore 'already exists' message)
  $ bin/dev

  #########################################################################################

  💡 AI-Powered Development Tip:
  To enable full Rails-aware features for AI assistants, install Rails MCP server:
  $ gem install rails-mcp-server

  #########################################################################################
", :green
end
