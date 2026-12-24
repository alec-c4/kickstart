# frozen_string_literal: true

copy_file ".github/workflows/inactive_issues.yml", force: true
copy_file ".github/workflows/label_issues.yml", force: true
copy_file ".github/workflows/dependabot-automerge.yml", force: true
copy_file ".github/dependabot.yml", force: true
directory ".github/ISSUE_TEMPLATE", force: true

ci_workflow = ".github/workflows/ci.yml"

# Rails generates no test job with --skip-test: run RSpec, including the Playwright e2e specs, in CI.
if File.exist?(ci_workflow)
  e2e = TEMPLATE_NAME != "api"
  javascript_packages = File.exist?("package.json")
  asset_build =
    case TEMPLATE_NAME
    when "esbuild_tailwind" then "yarn build && yarn build:css"
    when "importmap_tailwind" then "bin/rails tailwindcss:build"
    end

  steps = [
    "      - name: Checkout code",
    "        uses: actions/checkout@v7",
    "",
    "      - name: Set up Ruby",
    "        uses: ruby/setup-ruby@v1",
    "        with:",
    "          bundler-cache: true"
  ]
  if e2e || javascript_packages
    steps += ["", "      - name: Set up Node.js", "        uses: actions/setup-node@v7", "        with:",
              "          node-version: lts/*"]
  end
  # Node.js 25+ no longer ships Corepack, which runs the Yarn version pinned in package.json.
  if javascript_packages
    steps += ["", "      - name: Install JavaScript dependencies",
              "        run: npm install --global corepack && corepack enable && yarn install --immutable"]
  end
  if e2e
    steps += ["", "      - name: Install Playwright browser",
              "        run: npx --yes playwright install --with-deps chromium"]
  end
  steps += ["", "      - name: Build assets", "        run: #{asset_build}"] if asset_build
  steps += ["", "      - name: Prepare database", "        run: bin/rails db:prepare",
            "", "      - name: Run tests", "        run: bundle exec rspec"]

  test_job = [
    "",
    "  test:",
    "    runs-on: ubuntu-latest",
    "    services:",
    "      postgres:",
    "        image: postgres",
    "        env:",
    "          POSTGRES_USER: postgres",
    "          POSTGRES_PASSWORD: postgres",
    "        ports:",
    "          - 5432:5432",
    "        options: --health-cmd=\"pg_isready\" --health-interval=10s --health-timeout=5s --health-retries=3",
    "    env:",
    "      RAILS_ENV: test",
    "      DB_HOST: localhost",
    "    steps:",
    *steps
  ]
  append_to_file ci_workflow, "#{test_job.join("\n")}\n"
end

# One stable check name for branch protection: Dependabot auto-merge waits for it,
# whichever jobs Rails generated for this stack.
if File.exist?(ci_workflow)
  require "yaml"

  ci_jobs = YAML.load_file(ci_workflow).fetch("jobs").keys
  ci_results = ci_jobs.to_h { |job| ["#{job.upcase.tr('-', '_')}_RESULT", job] }

  lines = [
    "",
    "  ci:",
    "    name: CI",
    "    if: always()",
    "    needs: [#{ci_jobs.join(', ')}]",
    "    runs-on: ubuntu-latest",
    "    steps:",
    "      - name: Require the existing CI jobs to succeed",
    "        env:",
    *ci_results.map { |variable, job| "          #{variable}: ${{ needs.#{job}.result }}" },
    "        run: |",
    *ci_results.keys.map { |variable| %(          test "$#{variable}" = success) }
  ]
  append_to_file ci_workflow, "#{lines.join("\n")}\n"
end
