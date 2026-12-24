# frozen_string_literal: true

# cssbundling-rails installs Tailwind with Bun whenever `bun` is on PATH and a yarn.lock exists:
# it writes bun.lock and a `bunx` build:css script and leaves yarn.lock stale, so CI's
# `yarn install --immutable` fails. Kickstart apps use Yarn, so switch them back.
# Fixed upstream but unreleased after 1.4.3: https://github.com/rails/cssbundling-rails/issues/169
if File.exist?("bun.lock")
  remove_file "bun.lock"
  gsub_file "package.json", '"bunx @tailwindcss/cli ', '"npx @tailwindcss/cli '
  run "yarn install"
end
