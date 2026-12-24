# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.8.0] - 2026-12-25

### Added

- Generated apps run RSpec, including the Playwright e2e specs, in a `test` job of `.github/workflows/ci.yml` (Rails generates none with `--skip-test`)
- Generated apps enable Dependabot auto-merge for patch and minor updates (`.github/workflows/dependabot-automerge.yml`) and get a `CI` job in `.github/workflows/ci.yml` that waits for every generated CI job, to use as the single required status check
- `Generate apps` workflow: every Monday, on demand and on pull requests that change the templates, generates an app from each template with the latest releases and runs RuboCop, Zeitwerk, Brakeman, ERB Lint, the TypeScript checks, RSpec and actionlint in it, and requires a clean working tree
- Repository CI runs RuboCop on the template scripts, with the version locked in `Gemfile.lock` and updated by Dependabot
- Repository CI lints its own workflows and the ones copied into generated apps with actionlint
- `RUBY_REQUIREMENT` (`>= 3.2.0`) declared alongside `RAILS_REQUIREMENT`, enforced by a new `assert_minimum_ruby_version` check; exposed as `TEMPLATE_METADATA[:ruby_version]`

### Changed

- Extracted the per-entrypoint "SHARED CODE" block (version requirements, `assert_minimum_*`, `gemfile_requirement`, `set_variant_source_path`, `show_post_install_message`) into `src/shared/bootstrap.rb`, loaded via `apply` — one source of truth instead of seven copies that had drifted apart. Each entrypoint keeps only `add_template_repository_to_source_path` (it is `__FILE__`-bound)
- Inertia templates require `inertia_rails` 3.22 or newer, whose installer adds the TypeScript checkers (`vue-tsc`, `svelte-check`) to `devDependencies`; the template no longer adds them itself
- Generated apps use `image_processing` 2.3 with an explicit `ruby-vips`, loaded only when an image is processed so apps boot without libvips (1.x had unfixed security issues; 2.x no longer depends on a processor), and leave `marcel` and `shoulda-matchers` unpinned so Bundler picks the newest compatible releases; the unused `shoulda-context` release candidate is dropped
- Generated apps install `standard` 1.57 or newer from RubyGems instead of the GitHub `main` branch; the floor keeps Bundler from resolving RuboCop plugin constraints by falling back to an old `standard`
- Generated apps' inactive issue workflow uses `actions/stale` v11, pinned to its commit SHA
- Generated `mise.toml` pins Ruby to the version in `.ruby-version` and Node to the current LTS instead of `latest`, matching CI
- Generated Lefthook pre-commit hook runs RuboCop only on staged Ruby files and stages its fixes; RSpec moved to pre-push
- Inertia templates no longer add `tailwind.config.js`, which Tailwind CSS v4 never loaded; class-based dark mode is declared with `@custom-variant` in `application.css`, as the Tailwind docs recommend

### Fixed

- Fixed `importmap_tailwind` and `esbuild_tailwind` installation failing on ViewComponent 4 — the preview layout is now set with `previews.default_layout`; `rails zeitwerk:check` also covers `spec/components/previews`
- Fixed `vite_tailwind` installation failing when Vite was released less than a day ago — `vite install` now uses Yarn, which applies its minimal package age instead of adding a version npm picked
- Fixed `mise` reporting the generated `mise.toml` as untrusted during installation
- Fixed the generated `spec/i18n_spec.rb` failing in Inertia templates — the locale files are now normalized
- Fixed `inertia_vue` failing to build — the frontend now uses `i18next-vue`, which `inertia_i18n` installs, instead of the missing `vue-i18n`; theme option keys are detected by the translation health check
- Fixed `yarn check` errors in `inertia_react` and `inertia_vue`, and React/Svelte type checks writing `vite.config.mjs` and `vite.config.d.mts` to the app root
- Fixed `esbuild_tailwind` apps generated on machines with Bun installed: cssbundling-rails added Tailwind with Bun, leaving `bun.lock`, a `bunx` build script and a stale `yarn.lock`; the template now switches them back to Yarn
- Fixed hard-coded English on the landing, static and error pages of `importmap_tailwind`, `esbuild_tailwind` and `vite_tailwind`: their text now comes from `config/locales/en.yml` and `ru.yml`
- Fixed every `git push` failing in `importmap_tailwind` apps: the pre-push hook ran `yarn npm audit` in an app without `package.json`
- Fixed `mise test` failing in Vite and Inertia apps: every `parallel_rspec` process started its own Vite build and Vite refused the concurrent ones; the task now builds the test assets once first
- Repository template scripts pass RuboCop

## [1.7.1] - 2026-05-30

### Added

- Added `oj_serializers` gem replacing `jbuilder` in all templates (`api`, `inertia_react`, `inertia_vue`, `inertia_svelte`) — generates `app/serializers/application_serializer.rb` with a base `OjSerializers::Serializer` class
- Added `types_from_serializers` gem to Inertia variants — auto-generates TypeScript types from serializers into `app/frontend/types/serializers/` during development; initializer configured at `config/initializers/types_from_serializers.rb`
- Created `app/serializers/.keep` early in Inertia setup so `types_from_serializers` can watch the directory when the Rails environment loads

### Fixed

- Fixed duplicate `svelte-check` and `vue-tsc` installation in Inertia templates — `inertia:install --typescript` places these packages in regular `dependencies` instead of `devDependencies` (upstream bug in inertia-rails); the template now skips `yarn add -D` if the package is already present anywhere in `package.json`

## [1.7.0] - 2026-05-25

### Added

- New `vite_tailwind` template — Rails app with Vite and Tailwind CSS v4; replaces `jsbundling-rails` and `cssbundling-rails` with `vite_rails`, uses `@tailwindcss/vite` plugin, and puts JS/CSS entry points under `app/frontend/`

### Fixed

- Fixed `command not found: svelte-check` error in Inertia Svelte projects and `command not found: vue-tsc` in Inertia Vue projects — the `inertia:install` generator defines a `check` script in `package.json` that references these tools but does not install them as devDependencies; `svelte-check` and `vue-tsc` are now installed explicitly via `yarn add -D` during template setup
- Fixed `yarn audit` task in `esbuild_tailwind` `mise.toml` — was using Yarn v1 syntax (`yarn audit`), now uses Yarn Berry syntax (`yarn npm audit`) consistent with `lefthook.yml`

## [1.6.6] - 2026-05-13

### Fixed

- Fixed `svelte-check` warnings "Non-relative paths are not allowed when 'baseUrl' is not set" — `@/*` and `~/*` path aliases in `compilerOptions.paths` were written without the `./` prefix introduced by the 1.6.5 block replacement; TypeScript requires relative paths when `baseUrl` is absent

## [1.6.5] - 2026-05-13

### Fixed

- Fixed duplicate `@/*` path alias in `tsconfig.json` for Inertia Svelte projects — the old `inject_into_file` approach appended a new entry without removing the original ones from `inertia:install`; replaced with a full-block regex substitution that rewrites the entire `paths` object
- Fixed RuboCop offenses appearing in the initial commit for `config/initializers/inertia_i18n.rb` — the `inertia_i18n:install` generator was wrapped in a nested `after_bundle` that queued past the `rubocop -A` step; unwrapped to run inline so RuboCop fires after the initializer is generated
- Fixed `svelte-check` warning "Referenced project may not disable emit" — `tsconfig.node.json` had both `"composite": true` and `"noEmit": true`, which conflict when the file is used as a project reference; replaced `"noEmit": true` with `"types": ["node"]`
- Fixed broken `import path from "path"` injection into `vite.config.ts` for Inertia React and Vue projects — single-quoted Ruby string `'\n'` produced a literal backslash-n instead of a newline; changed to a double-quoted string

## [1.6.4] - 2026-04-29

### Fixed

- Removed deprecated `future` flags (`useDataInertiaHeadAttribute`, `useDialogForErrorModal`, `preserveEqualProps`) from `createInertiaApp` in all Inertia variants (React, Vue, Svelte) — these options are now the default in Inertia.js v2+

## [1.6.3] - 2026-04-29

### Added

- `inertia_i18n:watch` process automatically appended to `Procfile.dev` during Inertia i18n setup, enabling live translation file sync in development
- Frontend locale files (`ui.en.yml`, `ui.ru.yml`) added to `variants/inertia_shared/config/locales/frontend/`

### Fixed

- Removed `inertia: true` metadata from Inertia shared request specs (`landing_spec.rb`, `pages_spec.rb`) — standard `type: :request` is sufficient and avoids unnecessary Inertia-specific test wrappers

## [1.6.2] - 2026-04-28

### Fixed

- Fixed Svelte page template issues in the Inertia Svelte variant (`Home`, `About`, `Terms`, `Privacy`)
- Fixed Svelte layout/component issues in the Inertia Svelte variant (`Layout`, `Flash`) to improve generated app stability

## [1.6.1] - 2026-04-28

### Changed

- Pagy initializer is now generated directly by the template instead of being downloaded at install time
- Normalized template generator code style (heredocs/indentation) across Inertia and classic shared installers

### Removed

- Universal LLM (AI) bootstrap from all templates (no longer generates `.claude.json`, `opencode.json`, `AGENTS.md`, `CLAUDE.md`, and related `.env` scaffolding)

### Fixed

- Staging environment snippets now append properly indented YAML to `config/database.yml` and `config/cable.yml`

## [1.6.0] - 2026-03-26

### Fixed

- Added missing `pagy` gem to `api` template `Gemfile`
- Manual setup for `madmin` admin panel (routing and base controller) across all UI templates to bypass generator database connection requirements during project creation

## [1.5.0] - 2026-02-23

### Added

- E2E smoke test `spec/e2e/landing_spec.rb` generated automatically with the app name, confirming the landing page renders on setup
- `inertia_i18n:test` generator run on project creation to scaffold the translation health spec

### Fixed

- `inertia_i18n` setup now runs `bundle exec rake inertia_i18n:convert` immediately after install, so frontend JSON locale files are synced with backend YAML from the start (previously the generated JSON had mismatched default keys causing spec failures)

### Removed

- Removed auto-generated `config/initializers/inertia.rb` — `InertiaRails` defaults are sufficient and the initializer was adding noise to new projects

## [1.4.0] - 2026-02-23

### Removed

- Removed `active_decorator` gem from all templates — dropped `app/decorators/` directory and `src/shared/gems_active_decorator.rb` installer

## [1.3.1] - 2026-02-23

### Added

- Generated `.claudeignore` file to exclude non-essential paths (logs, tmp, assets, node_modules) from Claude indexing

### Changed

- Improved `CLAUDE.md` / `AGENTS.md` content: added Project Stack section, expanded MCP Tools section with `chrome-devtools`/`playwright` guidance, restructured Technical Standards into dedicated subsections (Rails & Architecture, Testing, Code Quality)

### Fixed

- Removed `~> 9.0` version constraint from `pagy` gem in all Gemfile templates — the constraint caused a `NameError: uninitialized constant Pagy::OPTIONS` because the downloaded initializer targets Pagy v40+ while the locked version was v9.x

## [1.3.0] - 2026-02-16

### Added

- Integrated universal LLM (AI) configuration across all templates (`src/shared/llm.rb`)
- Integrated `e2e` gem for blazingly fast Playwright-powered testing in all UI templates
- Integrated `inertia_i18n` gem for modern, unified i18n management in all Inertia-based templates
- Automated generation of AI assistant configuration files: `.claude.json`, `opencode.json`, `CLAUDE.md` and `AGENTS.md`
- Built-in support for Model Context Protocol (MCP) servers: `rails-mcp-server`, `postgres`, `github`, `context7`, and optional `chrome-devtools`/`playwright`
- Standardized AI development guidelines based on established project philosophy and TDD practices

### Changed

- Enhanced `mise.toml` to automatically load both `.env` and `.env.local` environment files
- Refined `.gitignore` and `.dockerignore` to specifically protect `.env.local` and secret files

## [1.2.0] - 2026-01-01

### Added

- i18n support for Inertia templates (React, Vue, Svelte) with `i18n-tasks` gem
- Theme toggle component for all Inertia templates (light/dark mode with system preference detection)
- Language switcher component for all Inertia templates (English/Russian)
- i18n configuration files (`i18n-tasks.yml`) and locale files (en.yml, ru.yml)
- Tailwind dark mode support with class-based strategy
- Frontend i18n implementation for React, Vue, and Svelte with locale files
- `finalize_layouts.rb` script for post-processing Inertia layouts
- `setup_components.rb` script for installing i18n and theme components
- `update_application_css.rb` script for Tailwind dark mode configuration
- Cleanup script for removing unnecessary generated files in Inertia templates
- Explicit `vite.json` configuration for Inertia templates

### Changed

- Consolidated Yarn/corepack configuration into single `src/shared/yarnconfig.rb` file
- Merged devcontainer Yarn configuration into `yarnconfig.rb` for better organization
- Updated layouts meta tags across all templates for better SEO
- Moved Flash component to `lib/components` directory in Inertia templates
- Reorganized Inertia component structure for better maintainability
- Streamlined mise.toml tasks across all templates
- Updated all Inertia pages to use i18n translations

### Removed

- `src/esbuild_tailwind/yarnconfig.rb` (consolidated to shared)
- `src/shared/devcontainer.rb` (merged into yarnconfig.rb)
- `src/shared/devcontainer_yarn.rb` (merged into yarnconfig.rb)
- yarn-related tasks from `importmap_tailwind` mise.toml (doesn't use Yarn)
- `bundler-leak` gem (reached end of life)

### Fixed

- TypeScript type definitions in React Inertia templates
- Layout configuration and rendering in Inertia templates
- Component import paths in Inertia templates
- Vite.json generation timing for Inertia templates

## [1.1.1] - 2025-11-26

### Changed

- Renamed `src/shared` to `src/classic_shared` and `variants/shared` to `variants/classic_shared` to distinguish classic Rails from Inertia templates
- Consolidated three duplicate `inertia_setup.rb` files into single `src/inertia_shared/gems_inertia.rb` with automatic framework detection
- Reorganized README Quick Reference to show interactive installer first
- Updated Custom Error Pages documentation to include all templates
- All template files now use new directory structure (esbuild_tailwind.rb, importmap_tailwind.rb, inertia_react.rb, inertia_svelte.rb, inertia_vue.rb)

### Fixed

- Vite helpers now available in RSpec tests for Inertia templates
- InertiaRails deprecation warning resolved with dedicated initializer
- Custom error pages working correctly for Inertia templates
- Route files (`dev.rb`, `errors.rb`) copying correctly from `inertia_shared`
- Removed incorrect layouts causing blank pages in Inertia applications

### Added

- `src/inertia_shared` and `variants/inertia_shared` directories for shared Inertia functionality
- Complete error handling setup (controller, views, routes) for Inertia templates
- Frontend pages (About, Terms, Privacy) for React, Vue, and Svelte
- RSpec configuration for Inertia templates with test coverage (14 tests passing)
- Route files for classic templates (dev, landing, pages, support)
- Application helper for classic templates

### Removed

- Duplicate `src/inertia_{react,vue,svelte}/inertia_setup.rb` files
- Incorrect layout files (`landing.html.erb`, `plain.html.erb`) from Inertia variants
- Unnecessary `.keep` files from Inertia template spec directories

## [1.1.0] - 2025-11-20

### Added

- **New Templates**: `inertia_svelte`, `inertia_react`, and `inertia_vue` for modern SPA development with Inertia.js
- Vite Rails integration for Inertia templates (automatic installation via generator)
- Inertia.js (~> 3.0) setup with automatic generator integration
- Svelte 5 support with runes and reactivity (`<svelte:head>` for meta tags)
- React support with hooks and TypeScript (`<Head>` component)
- Vue 3 support with Composition API and TypeScript (`<Head>` component)
- Base Layout components for all Inertia frameworks
- Flash notification component for all Inertia frameworks with auto-dismiss
- Home page with consistent design across all templates
- InertiaShare concern for shared data across Inertia pages (app_name, flash messages)
- Generators configuration for Inertia templates (skip JavaScript, assets, stylesheets, helpers)
- Tailwind CSS auto-configuration for Inertia templates
- Separate `inertia_shared/general.rb` for Inertia-specific layout handling
- Accessibility improvements (aria-label on close buttons)

### Changed

- Updated `install.sh` to include all three Inertia templates
- Updated AVAILABLE_TEMPLATE_NAMES in all template files to include `inertia_vue`
- README documentation expanded with all three Inertia templates information
- Improved home pages for `importmap_tailwind` and `esbuild_tailwind` with modern design
- Inertia generator now uses `--force` flag to avoid interactive prompts

### Fixed

- Svelte 5 now uses `<svelte:head>` instead of importing non-existent `Head` component
- Layout components properly structured (no `<html>`, `<head>`, `<body>` in component)
- Application layout correctly generated by Inertia generator with Vite tags

## [1.0.3] - 2025-11-12

### Added

- Solid Queue multi-database setup for all templates (api, esbuild_tailwind, importmap_tailwind)
- Database configuration template (database.yml.tt) with separate databases for primary, cache, queue, and cable
- Automatic Solid Queue configuration in development environment
- Jobs process (`jobs: bin/jobs start`) in Procfile.dev
- New `db-reset` mise task for convenient database reset workflow
- Custom error pages (404, 422, 406, 500) for esbuild_tailwind and importmap_tailwind templates
- Rake task `dev:errors` to toggle custom error pages in development
- UI::AlertComponent for flash messages in application layout
- Inflections initializer with "UI" acronym support for view components
- Landing and plain layouts with MainConfig integration
- Pages controller (terms, privacy) and Landing controller (home, about)
- View component support files (view_component.rb, capybara.rb) for RSpec

### Changed

- Database setup tasks now use `db:prepare` and load schemas for cache/queue/cable databases
- Application layouts now use `MainConfig.app_name` and `MainConfig.base_url` from anyway_config
- Layout files are now copied from variant-specific directories instead of being modified via gsub
- RSpec setup now copies only common spec files, avoiding unnecessary files in API template
- Separated view-specific spec support files to gems_view_component.rb
- PWA manifest is now enabled by default in application layout

### Removed

- Unused `src/shared/repo.rb` file (functionality moved to template files)

### Fixed

- Spec/components and view component support files no longer copied to API projects
- Routes files are now variant-specific (esbuild/importmap) instead of shared

## [1.0.2] - 2025-01-15

### Added

- [better_html](https://github.com/Shopify/better-html) gem with spec
- [erb_lint](https://github.com/Shopify/erb_lint) gem
- [mission_control-jobs](https://github.com/rails/mission_control-jobs/) gem
- [active_interaction](https://github.com/AaronLasseigne/active_interaction) gem
- [anyway_config](https://github.com/palkan/anyway_config) gem
- [madmin](https://github.com/excid3/madmin/) gem
- [pagy](https://github.com/ddnexus/pagy) gem with official initializer
- [shrine](https://github.com/shrinerb/shrine) gem for file uploads
- [lockbox](https://github.com/ankane/lockbox) and [blind_index](https://github.com/ankane/blind_index) for encryption
- [view_component](https://github.com/ViewComponent/view_component) gem with Lookbook for frontend templates
- [parallel_tests](https://github.com/grosser/parallel_tests)
- static pages - home, about, terms and privacy
- application helpers for common view patterns

### Fixed

- `anyway_config` rubocop warning for `@instance ||= new` pattern

## [1.0.1] - 2024-09-15

### Added

- Template management system

### Fixed

- Remote template execution issue

## [1.0.0] - 2024-09-01

### Added

- Initial project setup
- API template
- Minimal template based on importmaps
- Esbuild/Tailwind template
- Shell-script to create rails app with pre-configured options

[Unreleased]: https://github.com/alec-c4/kickstart/compare/v1.8.0...master
[1.8.0]: https://github.com/alec-c4/kickstart/compare/v1.7.1...v1.8.0
[1.7.1]: https://github.com/alec-c4/kickstart/compare/v1.7.0...v1.7.1
[1.7.0]: https://github.com/alec-c4/kickstart/compare/v1.6.6...v1.7.0
[1.6.6]: https://github.com/alec-c4/kickstart/compare/v1.6.5...v1.6.6
[1.6.5]: https://github.com/alec-c4/kickstart/compare/v1.6.4...v1.6.5
[1.6.4]: https://github.com/alec-c4/kickstart/compare/v1.6.3...v1.6.4
[1.6.3]: https://github.com/alec-c4/kickstart/compare/v1.6.2...v1.6.3
[1.6.2]: https://github.com/alec-c4/kickstart/compare/v1.6.1...v1.6.2
[1.6.1]: https://github.com/alec-c4/kickstart/compare/v1.6.0...v1.6.1
[1.6.0]: https://github.com/alec-c4/kickstart/compare/v1.5.0...v1.6.0
[1.5.0]: https://github.com/alec-c4/kickstart/compare/v1.4.0...v1.5.0
[1.4.0]: https://github.com/alec-c4/kickstart/compare/v1.3.1...v1.4.0
[1.3.1]: https://github.com/alec-c4/kickstart/compare/v1.3.0...v1.3.1
[1.3.0]: https://github.com/alec-c4/kickstart/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/alec-c4/kickstart/compare/v1.1.1...v1.2.0
[1.1.1]: https://github.com/alec-c4/kickstart/compare/v1.1.0...v1.1.1
[1.1.0]: https://github.com/alec-c4/kickstart/compare/v1.0.3...v1.1.0
[1.0.3]: https://github.com/alec-c4/kickstart/compare/v1.0.2...v1.0.3
[1.0.2]: https://github.com/alec-c4/kickstart/releases/tag/v1.0.2
[1.0.1]: https://github.com/alec-c4/kickstart/releases/tag/v1.0.1
[1.0.0]: https://github.com/alec-c4/kickstart/releases/tag/v1.0.0
