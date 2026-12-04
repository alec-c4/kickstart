# frozen_string_literal: true

require "erb"
require "fileutils"
require "tmpdir"

# Exercises the documentation stage without Rails installation or external services.
class DocumentationGenerator
  ROOT = File.expand_path("..", __dir__)

  attr_reader :source_paths

  def initialize(destination)
    @destination = destination
    @source_paths = [ROOT]
    bootstrap = File.join(ROOT, "src/shared/bootstrap.rb")
    instance_eval(File.read(bootstrap), bootstrap)
  end

  def empty_directory(path, **)
    FileUtils.mkdir_p(File.join(@destination, path))
  end

  def copy_file(path, **)
    FileUtils.cp(find_source(path), File.join(@destination, path))
  end

  def template(path, **)
    source = find_source("#{path}.tt")
    File.write(File.join(@destination, path), ERB.new(File.read(source), trim_mode: "-").result(binding))
  end

  private

  def find_source(path)
    source_paths.map { |root| File.join(root, path) }.find { |source| File.file?(source) } ||
      raise("Missing template source: #{path}")
  end
end

COMMON_GUIDANCE = [
  "ActiveInteraction", "ApplicationInteraction", "Anyway Config", "Shrine", "Lockbox", "Blind Index", "Pagy",
  "Solid Queue", "red-green-refactor", "Signed-off-by", "bundle exec rspec spec/requests/health_spec.rb",
  "bundle exec rubocop", "zeitwerk:check"
].freeze

STACK_GUIDANCE = {
  "api" => [
    ["API-only", "OjSerializers", "rack-cors", "machine-readable error codes"],
    ["yarn", "Playwright", "ViewComponent", "InertiaI18n", "app/frontend"]
  ],
  "importmap_tailwind" => [
    ["importmap-rails", "config/importmap.rb", "tailwindcss:build", "ViewComponent", "Playwright"],
    ["yarn", "ESBuild", "@tailwindcss/vite", "InertiaI18n", "OjSerializers"]
  ],
  "esbuild_tailwind" => [
    ["ESBuild", "jsbundling-rails", "cssbundling-rails", "yarn build:css", "ViewComponent"],
    ["yarn vite", "importmap-rails", "InertiaI18n", "OjSerializers"]
  ],
  "vite_tailwind" => [
    ["TypeScript entrypoints", "@tailwindcss/vite", "@source", "yarn vite build", "ViewComponent"],
    ["yarn check", "importmap-rails", "InertiaI18n", "OjSerializers", "cssbundling-rails"]
  ],
  "inertia_react" => [
    ["React function components", "Inertia.js", "InertiaI18n", "inertia_i18n:convert", "types_from_serializers",
     "yarn check", "yarn vite build", "Playwright", "OjSerializers"],
    ["Vue 3 Composition API", "Svelte 5 runes", "ViewComponent", "importmap-rails", "cssbundling-rails"]
  ],
  "inertia_vue" => [
    ["Vue 3 Composition API", "Inertia.js", "InertiaI18n", "inertia_i18n:convert", "types_from_serializers",
     "yarn check", "yarn vite build", "Playwright", "OjSerializers"],
    ["React function components", "Svelte 5 runes", "ViewComponent", "importmap-rails", "cssbundling-rails"]
  ],
  "inertia_svelte" => [
    ["Svelte 5 runes", "Inertia.js", "InertiaI18n", "inertia_i18n:convert", "types_from_serializers",
     "yarn check", "yarn vite build", "Playwright", "OjSerializers"],
    ["React function components", "Vue 3 Composition API", "ViewComponent", "importmap-rails", "cssbundling-rails"]
  ]
}.freeze

def verify_instructions(variant, path)
  instructions = File.read(path)
  required, forbidden = STACK_GUIDANCE.fetch(variant)
  missing = (COMMON_GUIDANCE + required).reject { |text| instructions.include?(text) }
  unexpected = (forbidden + ["<%", "shadcn-svelte components"]).select { |text| instructions.include?(text) }
  raise "#{variant}: missing guidance: #{missing.join(', ')}" unless missing.empty?
  raise "#{variant}: unrelated or unrendered guidance: #{unexpected.join(', ')}" unless unexpected.empty?
end

variants = Dir.glob(File.join(DocumentationGenerator::ROOT, "*.rb")).map { |path| File.basename(path, ".rb") }
variants.each do |variant|
  Object.const_set(:TEMPLATE_NAME, variant)
  Dir.mktmpdir("kickstart-agents-") do |destination|
    generator = DocumentationGenerator.new(destination)
    generator.set_variant_source_path(variant)
    docs = File.join(DocumentationGenerator::ROOT, "src/shared/docs.rb")
    generator.instance_eval(File.read(docs), docs)

    path = File.join(destination, "AGENTS.md")
    raise "#{variant}: AGENTS.md was not generated" unless File.file?(path)

    verify_instructions(variant, path)

    entrypoint = File.read(File.join(DocumentationGenerator::ROOT, "#{variant}.rb"))
    raise "#{variant}: documentation stage is not wired" unless entrypoint.include?('apply "src/shared/docs.rb"')

    puts "PASS #{variant}: generates instructions and commands for the installed stack"
  end
ensure
  Object.send(:remove_const, :TEMPLATE_NAME)
end
