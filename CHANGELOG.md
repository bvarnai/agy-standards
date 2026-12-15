# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.6.0] - 2026-12-15

### Added
- Rust (`standards/rust.md`) and layered pure-Rust GUI utility (`standards/rust-ui.md`) engineering standards, stack routing (`fragments/stack-routing.md`), `cargo install` approval gate (`rules/GEMINI.md`), and Rust verification/manifest hooks in `s3-implement` and `s5-audit` (`#67`).

### Changed
- Standardized plan mode references to `/plan` across `README.md`, `fragments/spec-driven.md`, and `fragments/stack-routing.md`, and refined `docs/walkthrough.md` and `docs/spec-templates.md`.
- Added `plugin.json` to the manifest audit list in `skills/s5-audit/SKILL.md` and extended `tests/lint/conventions.bats` and `tests/lint/permissions.bats` to cover workspace skills in `.agents/skills/`.

## [0.5.0] - 2026-12-10

### Added
- General specification template (`skills/s0-spec/templates/general.md`) for non-CLI and hybrid systems and template maintainer guide (`docs/spec-templates.md`) (`#63`).
- Usage indicator recommendations (`context`, `quota`, `reset`) in `README.md`.

### Changed
- Hardened template loading in `skills/s0-spec/SKILL.md` to read linked templates directly instead of listing symlinked plugin directories (`#63`).
- Switched default model guidance in `README.md`, `docs/philosophy.md`, and `docs/walkthrough.md` to Antigravity Orchestrator (`agy` `>= 1.5.17`) (`#65`).

### Removed
- Manual model/effort compass (`docs/models.md`, `.agents/skills/standards-models/SKILL.md`) and `metadata.recommended_flags` from skill frontmatter (`#65`).

## [0.4.0] - 2026-12-03

### Added
- Leading-digit skill name guard (`rules/GEMINI.md`, `tests/lint/frontmatter.bats`) rejecting skill directories starting with `[0-9]` (`#61`).
- Plugin skill discovery parity test (`tests/lint/plugin.bats`) verifying `agy plugin validate` discovers every `skills/*/SKILL.md` on disk (`#61`).

### Changed
- **BREAKING:** Prefixed lifecycle skills `00-spec`..`06-release` as `s0-spec`..`s6-release` (`/standards:s0-spec` through `/standards:s6-release`) to work around an upstream `agy` `>=1.5.21` version-folder skill discovery bug (`#61`).

## [0.3.0] - 2026-11-25

### Added
- `/standards:01-roadmap` skill (`skills/01-roadmap/SKILL.md`) to partition `docs/spec/` into dependency-ordered vertical slices tracked in a transient `docs/roadmap.md` on an integration branch, with release-agnostic `Scope`/`Goal` fields and `epic(<component>): <short title>` parent ticket titles (`#55`, `#57`, `#59`).
- Epic-aware workflow guidance for child slice branches on an integration branch in `skills/02-issue/SKILL.md`, `skills/03-implement/SKILL.md`, and `docs/philosophy.md` (`#55`).
- `metadata.lifecycle_stage` parity verification in `tests/lint/helpers.bash` and `tests/lint/frontmatter.bats` (`#55`).
- PEP 639 SPDX license metadata and Ruff `>=0.17` `extend-exclude = ["*.md"]` guidance in `standards/python.md` (`#55`).

### Changed
- **BREAKING:** Renumbered lifecycle skills `01-issue`..`05-release` to `02-issue`..`06-release` (`/standards:02-issue` through `/standards:06-release`) to insert `/standards:01-roadmap` (`#55`).
- Updated `skills/04-docs/SKILL.md` and `skills/05-audit/SKILL.md` to exclude or verify transient `docs/roadmap.md` files, and added `plugin.json` to the release manifest list in `skills/06-release/SKILL.md` (`#55`).
- Updated `README.md`, `docs/models.md`, `docs/walkthrough.md`, `tests/README.md`, and `.agents/skills/standards-models/SKILL.md` for the `00`–`06` two-path workflow (`#55`).

### Fixed
- Replaced `### [Type]: Short title (matching Git conventions)` in `skills/02-issue/SKILL.md` with `### <type>(<component>): <short title>` to prevent literal brackets in drafted issue titles (`#55`).

## [0.2.0] - 2026-11-20

### Added
- Python engineering standards (`standards/python.md`) and stack routing for `pyproject.toml`, `setup.py`, and `requirements.txt` (`#49`).
- Workspace-local skill naming rule (`## Antigravity skill naming` in `rules/GEMINI.md`) and `<plugin-name>-` prefix lint enforcement in `tests/lint/frontmatter.bats` (`#51`).

### Changed
- Sorted model recommendations (`docs/models.md`) and `/standards-models` evaluation criteria chronologically by development lifecycle stage (`00-spec` through `05-release`) (`#51`).
- Renamed workspace skills `.agents/skills/models` and `.agents/skills/harmonize` to `standards-models` and `standards-harmonize` (`#51`).
- Aligned `tests/README.md` and `docs/philosophy.md` with workspace skill lint coverage and Python stack markers (`#53`).

## [0.1.0] - 2026-11-18

### Added
- Native Antigravity plugin manifest (`plugin.json`) and monochrome mark (`assets/logo.svg`).
- Always-on rule entrypoint (`rules/GEMINI.md`) importing spec-driven, commit convention, and stack-routing fragments (`fragments/`).
- Stack-specific engineering standards for Go (`standards/go.md`), Java (`standards/java.md`), embedded C/C++ (`standards/embedded.md`), and Shell/Bash (`standards/shell.md`).
- Lifecycle skills (`skills/00-spec` through `skills/05-release`) covering specs, issue drafting, implementation, documentation review, pre-release audit, and release tagging.
- Static lint test suite (`tests/lint/*.bats`) validating frontmatter, relative links, rule byte budget, commit templates, and permission declarations.
- Documentation covering engineering philosophy (`docs/philosophy.md`), model/effort recommendations (`docs/models.md`), and an end-to-end walkthrough (`docs/walkthrough.md`).
