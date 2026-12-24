# frozen_string_literal: true

copy_file ".editorconfig", force: true
template "README.md", force: true
copy_file ".gitignore", force: true
copy_file "mise.toml", force: true
# Match the Ruby that Rails wrote to .ruby-version (and CI reads), which mise does not read by default.
gsub_file "mise.toml", 'ruby = "latest"', %(ruby = "#{RUBY_VERSION}")
# mise refuses to load a config file it has not seen before; this one was just written by the template.
system("mise trust --quiet mise.toml") if system("command -v mise > /dev/null")
copy_file "lefthook.yml", force: true
copy_file "Brewfile", force: true

copy_file ".rubocop.yml", force: true
copy_file ".rubocop_rails.yml", force: true
copy_file ".rubocop_rspec.yml", force: true
copy_file ".rubocop_strict.yml", force: true
copy_file ".rubocop_todo.yml", force: true

# Copy vite.json early to prevent "file not found" errors during bundle install
copy_file "config/vite.json", force: true

# Create app/serializers early so types_from_serializers can watch it when Rails environment loads
create_file "app/serializers/.keep"

# For Inertia templates, layouts will be copied at the end after Inertia generator runs
