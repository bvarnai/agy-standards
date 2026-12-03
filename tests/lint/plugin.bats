#!/usr/bin/env bats
# Static and CLI checks: plugin skill discovery matches skills/*/SKILL.md on disk.

setup() {
  load helpers
  PLUGIN_DIR="${BATS_TEST_TMPDIR}/plugin"
}

# make_plugin <dir> <skill-name>...: creates minimal skills/<name>/SKILL.md files.
make_plugin() {
  local dir="$1"
  shift
  local skill

  mkdir -p "${dir}"
  for skill in "$@"; do
    mkdir -p "${dir}/skills/${skill}"
    printf '%s\n' "---" "name: ${skill}" "description: Demo skill." "---" "# ${skill}" \
      >"${dir}/skills/${skill}/SKILL.md"
  done
}

@test "agy plugin validate discovers every skill in skills/" {
  if ! command -v agy >/dev/null 2>&1; then
    skip "agy not on PATH"
  fi
  run check_plugin_skill_count "${REPO_ROOT}"
  assert_success
}

@test "skill count check passes when reported count matches skills on disk" {
  make_plugin "${PLUGIN_DIR}" s0-spec s1-roadmap s2-issue
  run check_plugin_skill_count "${PLUGIN_DIR}" \
    $'Validating demo (plugin.json)\n\n  skills 3 · agents 0 · rules 1\n\n✔ Validation passed'
  assert_success
}

@test "skill count check fails when agy drops skills" {
  make_plugin "${PLUGIN_DIR}" 00-spec 01-roadmap 02-issue
  run check_plugin_skill_count "${PLUGIN_DIR}" \
    $'Validating demo (plugin.json)\n\n  skills 1 · agents 0 · rules 1\n\n✔ Validation passed'
  assert_failure
  assert_output --partial "discovered 1 skill(s), expected 3"
}

@test "skill count check fails when output cannot be parsed" {
  make_plugin "${PLUGIN_DIR}" s0-spec
  run check_plugin_skill_count "${PLUGIN_DIR}" "unexpected output"
  assert_failure
  assert_output --partial "could not parse skill count"
}
