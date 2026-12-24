# frozen_string_literal: true

empty_directory "docs", force: true
copy_file ".erdconfig", force: true
template "AGENTS.md", force: true
