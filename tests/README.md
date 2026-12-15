# Tests

Static checks for the plugin's prompt files and manifest. No agent runs, no model calls, and no network—every check runs locally against files on disk (plus `agy plugin validate` when `agy` is on `PATH`), making them deterministic and safe to run on every change or in CI.

| File | What it checks |
| :--- | :--- |
| `lint/frontmatter.bats` | Every `skills/*/SKILL.md` and `.agents/skills/*/SKILL.md` has YAML frontmatter with a non-empty `description`, a `name` matching its directory, no leading digit in the skill name, a `metadata.lifecycle_stage` matching its directory when declared, and a `<plugin-name>-` prefix on workspace skills. |
| `lint/links.bats` | Every relative Markdown link and `@[…](…)` import in `rules/`, `skills/`, `.agents/skills/`, `standards/`, `fragments/`, `docs/`, and `README.md` resolves. Links inside code blocks and inline code are ignored. |
| `lint/budget.bats` | `rules/GEMINI.md` plus its `@` imports stays within Antigravity's [24,000-byte rule cap](https://antigravity.google/docs/rules-workflows). Over the cap, Antigravity truncates the file. |
| `lint/conventions.bats` | No commit template in `skills/` or `.agents/skills/` uses an issue number as its scope (`feat(#42): …`), no rule or skill calls the GitHub CLI (`gh …`), and every plugin skill uses the canonical tone fragment reference. |
| `lint/permissions.bats` | Every `skills/*/SKILL.md` and `.agents/skills/*/SKILL.md` declares exactly one `- **Permission:**` line, and no rule or skill proposes pushing `main` or `master`. |
| `lint/plugin.bats` | Verifies that `agy plugin validate` discovers every `skills/*/SKILL.md` directory on disk (skipping the live check only when `agy` is absent on `PATH`), plus unit tests for count matching, dropped-skill mismatches, and parse failures. |

## Requirements

- [`bats-core`](https://github.com/bats-core/bats-core), [`jq`](https://jqlang.org/), and [`shellcheck`](https://www.shellcheck.net/) on `PATH`
- The [`bats-support`](https://github.com/bats-core/bats-support) and [`bats-assert`](https://github.com/bats-core/bats-assert) libraries in a directory listed in `BATS_LIB_PATH` (loaded with `bats_load_library`)
- Optional: `agy` on `PATH` to run the live `agy plugin validate` check in `lint/plugin.bats`

## Running

```bash
bats tests/lint
shellcheck tests/lint/helpers.bash
```

These checks catch structural problems. They don't check whether the agent behaves as intended. For that, reread the rules and skills as a whole, for example by running `/standards:s5-audit` against this repo before tagging a release.
