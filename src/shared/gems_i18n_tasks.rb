# frozen_string_literal: true

system("cp $(i18n-tasks gem-path)/templates/config/i18n-tasks.yml config/")
system("cp $(i18n-tasks gem-path)/templates/rspec/i18n_spec.rb spec/")
