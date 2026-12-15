---
name: s5-audit
description: Execute a read-only pre-release readiness audit across code, specifications, user documentation, test suites, and CI/release pipelines to identify P0 blockers before tagging. Activate before running /s6-release or /s5-audit.
metadata:
  lifecycle_stage: "s5-audit"
  mode: "interactive | one-shot"
---

# s5 — Pre-release audit

## Constraints & role
- **Tone:** Follow [strict-technical-tone.md](../../fragments/strict-technical-tone.md).
- **Permission:** None (read-only).
1. **Read-only boundary**: Perform inspection, static analysis, and test execution only. Do not mutate git state, create tags, or edit files.
2. **Signal over noise**: Report only concrete findings, drift, and actionable fixes—do not summarize what is already working well.

## Audit scope & evaluation criteria

### 1. Working tree, build & test verification
- Verify `git status` is clean (no uncommitted modifications or untracked build artifacts) and the active branch is the intended release target.
- Verify no transient `docs/roadmap.md` remains on the release branch (if auditing an integration branch before merging to the default branch, flag any remaining `Pending` slices in `docs/roadmap.md` as a `P0` blocker).
- Execute the full automated test suite (with race detection / memory checks enabled) and static analysis/linters (`go vet`, `ruff check`, `mypy`, `cargo clippy`, `shellcheck`, compiler warnings).

### 2. Manifest, version & sanity alignment
- Verify version strings, dependency matrices, and minimum runtime/compiler versions align across build manifests (`go.mod`, `pyproject.toml`, `pom.xml`, `Cargo.toml`, `CMakeLists.txt`, `plugin.json`), `.github/workflows/`, and `README.md`.
- Flag broken links, dead references, or obvious stale flags/examples without re-auditing documentation prose (owned by `/s4-docs`) or re-reading every source file.

### 3. Release governance, artifacts & CI/CD pipelines
- Verify the presence and completeness of standard repository and release files: `LICENSE`, `CHANGELOG.md` (with unreleased changes cataloged), `CONTRIBUTING.md` (when applicable), `.gitignore`, `.gitattributes`, and (if used by the repository) the `## 🤖 AI Disclosure` footer in root `README.md`.
- Audit CI/CD and release workflows (`.github/workflows/ci.yml`, `release.yml`, package manager publishers): automated test/lint gates, cross-platform artifact compilation, checksum generation, and badge/telemetry accuracy.

## Output contract
Produce a concise, actionable audit report containing:

1. **Verification checkpoint summary**:
   | Checkpoint | Status | Details |
   | :--- | :--- | :--- |
   | Working tree hygiene | Pass / Fail | ... |
   | Automated test suite & linter | Pass / Fail | ... |
   | Spec $\leftrightarrow$ Code $\leftrightarrow$ Docs alignment | Pass / Fail | ... |
   | Release & CI artifacts | Pass / Fail | ... |
   | **Release readiness verdict** | **GO** / **NO-GO** | **NO-GO** if any `P0` blocker exists |

2. **Prioritized findings** (omit empty tiers):
   - **Release blockers (`P0`):** Failing tests, critical spec/code/doc inconsistencies, broken build/release instructions, or missing legal/release artifacts that must be fixed before tagging.
   - **Technical & documentation debt (`P1`):** Undocumented edge cases/failure modes, happy-path bias, or fragile configurations.
   - **Polish & governance (`P2`):** Minor drift, community template gaps, or diagnostic/metric improvements.

3. **Remediation matrix**:
   | Priority | Finding | File / artifact | Concrete fix |
   | :--- | :--- | :--- | :--- |
   | `P0` / `P1` / `P2` | ... | `path/to/file` | Exact change required |
