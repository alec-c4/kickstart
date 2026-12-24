# frozen_string_literal: true

copy_file ".github/workflows/inactive_issues.yml", force: true
copy_file ".github/workflows/label_issues.yml", force: true
copy_file ".github/workflows/dependabot-automerge.yml", force: true
copy_file ".github/dependabot.yml", force: true
directory ".github/ISSUE_TEMPLATE", force: true

# One stable check name for branch protection: Dependabot auto-merge waits for it,
# whichever jobs Rails generated for this stack.
ci_workflow = ".github/workflows/ci.yml"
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
