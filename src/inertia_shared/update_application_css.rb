# frozen_string_literal: true

# Switch Tailwind v4 dark mode from prefers-color-scheme to the .dark class set by the theme toggle
application_css_path = "app/frontend/entrypoints/application.css"

if File.exist?(application_css_path)
  content = File.read(application_css_path)

  # Add dark mode variant if not already present
  unless content.include?("@custom-variant dark")
    content += "\n@custom-variant dark (&:where(.dark, .dark *));\n"
    File.write(application_css_path, content)
    say "✓ Added dark mode support to application.css", :green
  end
end
