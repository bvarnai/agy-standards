# Specification templates

Maintainer guide for [skills/s0-spec](../skills/s0-spec/SKILL.md) specification templates. This file is not loaded into downstream agent sessions.

| Template | Scope |
| :--- | :--- |
| [cli.md](../skills/s0-spec/templates/cli.md) | Pure CLI applications and shell toolkits (`--flag` tables, exit code matrix, TTY/color, `<subcommand>.md`) |
| [general.md](../skills/s0-spec/templates/general.md) | Non-CLI and hybrid systems (desktop, web/mobile, services, libraries, firmware, multi-component repos) |

## When to add a specialty template

Add a new `<domain>.md` only when **all three** conditions hold:

1. **Rule of two:** At least two real projects in that domain have used [general.md](../skills/s0-spec/templates/general.md) and repeated the same structural edits. Do not add speculative templates upfront.
2. **Distinct core primitives:** The domain requires different mandatory tables or sections—not just renamed headings from `general.md`.
   - Examples that qualify once the rule of two holds: `service.md` (endpoint/RPC matrix, status codes & error envelope, authn/authz, SLOs/rate limits), `embedded.md` (pinout/bus map, RAM/flash/stack budgets, ISR/DMA latency, watchdog/power states, HAL ports), `library.md` (public API & SemVer/ABI compatibility contract, thread-safety guarantees).
   - Stay on `general.md` for hybrid multi-component systems or one-off domain twists already covered by toggling `Include when:` optional sections.
3. **Single dominant archetype:** If a project combines multiple archetypes (for example, CLI + desktop GUI + web PWA), keep `docs/spec/global.md` on `general.md` and let each `docs/spec/<module>.md` define its own boundary.

## Required template contract

Every template under `skills/s0-spec/templates/` must match the structure and visual conventions of [cli.md](../skills/s0-spec/templates/cli.md) and [general.md](../skills/s0-spec/templates/general.md):

- **Template A + Template B:** Define `docs/spec/global.md` and `docs/spec/<unit>.md` inside fenced `markdown` blocks.
- **Core vs. optional split:** Separate `## Core sections (always included)` from `## Optional sections (omit when not applicable)`, and give every optional section an `*Include when:*` line so skip-reporting in `SKILL.md` works identically across templates.
- **Shared mandatory primitives:** Include `Invariants` (**Always** / **Never**), `Edge cases & boundary conditions`, a tabular error/fault matrix, `# Spec: <name> <unit>` with a one-line `[global.md](./global.md)` pointer, and `TC-01` Given / When / Then black-box verification scenarios.
- **No non-spec leakage:** Exclude implementation milestones (`docs/roadmap.md`) and local developer setup runbooks (`README.md` / `docs/`).
- **Formatting & lint hygiene:** Use sentence-case headings/labels, LF line endings, and keep example relative links (such as `[global.md](./global.md)`) inside fenced code blocks so `tests/lint/links.bats` does not flag them.

## Registration & verification

1. Add one row to the routing table in [skills/s0-spec/SKILL.md](../skills/s0-spec/SKILL.md) and to the table at the top of this guide.
2. Run `bats tests/lint` and verify all checks pass.
