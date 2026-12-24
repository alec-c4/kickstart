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

if File.exist?("app/views/layouts/application.html.erb")
  copy_file "app/views/layouts/application.html.erb", force: true
  copy_file "app/views/layouts/landing.html.erb", force: true
  copy_file "app/views/layouts/plain.html.erb", force: true
end
