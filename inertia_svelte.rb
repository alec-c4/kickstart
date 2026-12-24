# frozen_string_literal: true

#==============================================================================
# CONSTANTS - Template configuration and shared values
#==============================================================================

REPO_LINK = "https://github.com/alec-c4/kickstart.git"
AVAILABLE_TEMPLATE_NAMES = %w[
  api importmap_tailwind esbuild_tailwind vite_tailwind inertia_svelte inertia_react inertia_vue
].freeze
TEMPLATE_NAME = "inertia_svelte"

require "rails/all"

#==============================================================================
# BOOTSTRAP - Fetch the template repo, then load shared code from it
#==============================================================================

# __FILE__-bound, so it stays here (everything else lives in src/shared/bootstrap.rb).
def add_template_repository_to_source_path
  if __FILE__.match?(%r{\Ahttps?://})
    require "tmpdir"
    source_paths.unshift(tempdir = Dir.mktmpdir("kickstart-tmp"))
    at_exit { FileUtils.remove_entry(tempdir) }
    git clone: [
      "--quiet",
      REPO_LINK,
      tempdir
    ].map(&:shellescape).join(" ")

    # Check for specific branch in URL path (e.g., /kickstart/branch_name/template.rb)
    template_pattern = "(?:#{AVAILABLE_TEMPLATE_NAMES.join('|')})"
    if (branch = __FILE__[%r{kickstart/(.+)/#{template_pattern}\.rb}, 1])
      Dir.chdir(tempdir) { git checkout: branch }
    end
  else
    source_paths.unshift(File.dirname(__FILE__))
  end
end

add_template_repository_to_source_path
apply "src/shared/bootstrap.rb" # RAILS/RUBY_REQUIREMENT, asserts, gemfile_requirement, variant paths, post-install

#==============================================================================
# TEMPLATE LOGIC - Template-specific configuration and workflow
#==============================================================================

assert_minimum_ruby_version
assert_minimum_rails_version
set_variant_source_path(TEMPLATE_NAME)

TEMPLATE_METADATA = {
  name: TEMPLATE_NAME,
  description: "Rails app with Inertia.js and Svelte 5 for modern SPA development",
  features: %w[postgresql devcontainer rspec rubocop uuid i18n tailwind vite inertia svelte5 kamal solid_queue
               solid_cache solid_cable],
  rails_version: RAILS_REQUIREMENT,
  ruby_version: RUBY_REQUIREMENT
}.freeze

apply "src/inertia_shared/general.rb"
apply "src/shared/yarnconfig.rb"
apply "src/shared/packages.rb"

after_bundle do
  apply "src/inertia_shared/gems_inertia.rb"
  apply "src/inertia_shared/cleanup.rb"

  apply "src/inertia_shared/init_generators.rb"
  apply "src/shared/init_db_cli.rb"
  apply "src/shared/solid_queue_setup.rb"
  apply "src/shared/init_i18n.rb"

  apply "src/shared/env_rubocop.rb"
  apply "src/shared/migrations_uuid.rb"

  apply "src/inertia_shared/gems_anyway_config.rb"
  apply "src/shared/gems_pagy.rb"
  apply "src/shared/gems_active_interaction.rb"
  apply "src/inertia_shared/gems_oj_serializers.rb"

  apply "src/shared/gems_rspec.rb"
  apply "src/inertia_shared/rspec_inertia.rb"
  apply "src/shared/gems_i18n_tasks.rb"
  apply "src/shared/gems_lockbox.rb"
  apply "src/shared/gems_shrine.rb"
  apply "src/shared/e2e.rb"
  apply "src/inertia_shared/inertia_i18n.rb"
  apply "src/shared/gems_madmin.rb"

  apply "src/inertia_shared/custom_error_pages.rb"

  apply "src/shared/ci.rb"
  apply "src/shared/github.rb"

  apply "src/inertia_shared/setup_components.rb"

  apply "src/shared/docs.rb"
  apply "src/shared/staging_env.rb"
  apply "src/inertia_shared/finalize_layouts.rb"
  apply "src/shared/run_rubocop.rb"
  apply "src/shared/git_init.rb"

  show_post_install_message
end
