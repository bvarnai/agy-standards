# <img src="assets/logo.svg" width="28" height="28" alt="" align="absmiddle"> agy-standards

[Google Antigravity](https://antigravity.google) (`agy`) plugin bundling global rules, lifecycle skills, and language-specific standards.

> "Building the wrong thing is still a waste even when building is faster." — [Gergely Orosz, LDX3 New York 2026](https://www.youtube.com/watch?v=uErdlVHb8ow)
>
> "The old system scaled consistency. The new system must scale intent." — [Katie Dill, Stripe](https://www.youtube.com/watch?v=GLvFTMtw4Jk)

*In the era of AI coding, I still plan, write it down, and review the changes—focusing on intent and behavior rather than line-by-line code.*

---

## Approach

`agy-standards` structures development with `agy` around one habit: **agree on what you want to build and put it in writing before any code exists.**

That written record replaces long chat histories, where requirements get lost, and takes two forms:

- **Specifications (`docs/spec/`)**: Living requirements and design documents that describe how the project works (CLI flags, APIs, configuration, and behavior).
- **Issues**: Small, well-defined tasks that describe what needs to change, the edge cases to handle, and how to test it.

Each coding or review step can then start in a fresh session and read what it needs from these files. *(See [docs/philosophy.md](docs/philosophy.md) for why the workflow is built this way.)*

---

## Workflow

```mermaid
flowchart LR
    subgraph Upfront ["Upfront design"]
        Spec["Spec<br/>(/standards:s0-spec)"] -.-> Roadmap["Roadmap<br/>(/standards:s1-roadmap)"]
    end

    subgraph Daily ["Daily development loop"]
        Plan["Plan mode<br/>(/plan)"] --> Issue["Issue<br/>(/standards:s2-issue)"] --> Code["Implement<br/>(/standards:s3-implement)"]
    end

    subgraph Ship ["Release pipeline"]
        Docs["Docs<br/>(/standards:s4-docs)"] --> Audit["Audit<br/>(/standards:s5-audit)"] --> Release["Release<br/>(/standards:s6-release)"]
    end

    Roadmap -.->|"New project / module / epic"| Plan
    Code -->|"Next issue"| Plan
    Code -->|"Ready to ship"| Docs
```

1. **Upfront design (`/standards:s0-spec`, `/standards:s1-roadmap`, as needed)**:
   - **Write or update specs (`/standards:s0-spec`)**: Create or update `docs/spec/` when starting a new project, adding a module, designing a large feature/change, or documenting existing code.
   - **Slice a large spec (`/standards:s1-roadmap`)**: When a new or updated spec is too large for one PR, split the work into ordered vertical slices (`docs/roadmap.md` on an integration branch), then run the **Daily development loop** once per slice.
2. **Daily development loop (`/plan` $\rightarrow$ `/standards:s2-issue` $\rightarrow$ `/standards:s3-implement`)**:
   - **Plan (`/plan`)**: Discuss the problem and agree on the approach before touching code (or select the next `Pending` roadmap slice when inside an epic).
   - **Create issue (`/standards:s2-issue`)**: Turn the agreed plan or roadmap slice into a structured issue draft (`.issue-draft.md`) with acceptance criteria, edge cases, and test cases.
   - **Implement (`/standards:s3-implement`)**: Create a topic branch (off the default branch, or off the integration branch for epic slices), update `docs/spec/` and the code together, run tests and linters, and open a PR. Once all epic slices merge, remove `docs/roadmap.md` and merge the integration branch into `main`.
3. **Release pipeline (`/standards:s4-docs` $\rightarrow$ `/standards:s5-audit` $\rightarrow$ `/standards:s6-release`)**: When ready to release, review user docs, run a read-only audit across specs, code, and tests, and cut the release tag.

*(For a step-by-step example of how a full session looks in practice, see [docs/walkthrough.md](docs/walkthrough.md).)*

### Companion tool: [`git-brx`](https://github.com/bvarnai/git-brx) (optional)

`agy-standards` shapes how the agent plans, writes specs, codes, audits, and writes commits. `git-brx` serves a different purpose in the same workflow: it covers your side of it. It brings its own branching conventions and turns them into concrete commands (`git brx create`, `sync`, `publish`, `review`, and so on) on top of Git, so you can follow the workflow without being fluent in Git. It also ships its own agent skill; see its [AI agent integration guide](https://github.com/bvarnai/git-brx/blob/main/docs/user-guide/getting-started.md).

If `git-brx` is on `PATH`, the agent uses it for branches, syncing, and PRs. If not, the agent follows the project's own conventions.

### Working effectively

- **Use plan mode as an interview.** Give a rough 2-sentence idea and ask `agy` to challenge the edge cases and trade-offs. Answering a few sharp questions triggers the same design thinking that used to happen while coding by hand. Then let `/standards:s0-spec` or `/standards:s2-issue` draft the Markdown from your answers.
- **Prototype when the design isn't clear yet.** Build a rough, throwaway version to learn what works, then write the real design into `docs/spec/`.
- **Use the fast path for trivial changes.** Small fixes, doc edits, and dependency bumps don't need an issue.

---

## Plugin structure

```text
agy-standards/
├── plugin.json                         # Native agy plugin manifest
├── assets/logo.svg                     # Monochrome plugin mark
├── rules/                              # Universal always-on rule entrypoint
│   └── GEMINI.md                       # @-imports fragments + formatting, skill naming & approval gates
├── standards/                          # Stack-specific standards (routed via fragments/stack-routing.md)
│   ├── go.md                           # Go architecture, error wrapping, concurrency & testing
│   ├── python.md                       # Python CLI/service architecture, strict typing, ruff/mypy/pytest
│   ├── java.md                         # Modern Java idioms, null-safety, Maven/Gradle verification
│   ├── rust.md                         # Rust CLI/lib/service architecture, Google style, unsafe & Clippy
│   ├── rust-ui.md                      # Layered pure-Rust cross-platform GUI utility standards
│   ├── embedded.md                     # Embedded C/C++ deterministic memory, ISR safety, HAL
│   └── shell.md                        # Bash/Shell naming (kebab-case CLI), safety, shellcheck & Bats
├── skills/                             # Lifecycle slash commands (/standards:s0-spec .. /standards:s6-release)
│   └── <sN-skill>/SKILL.md             # Skill definition (+ templates/ where applicable)
└── fragments/                          # Shared rule & prompt fragments (spec-driven, git, stack-routing, tone)
```

---

## Universal lifecycle skills

Run these skills inside an interactive `agy` session (assuming the plugin is linked as `standards`):

| Stage | Slash command | When to run | Purpose |
| :--- | :--- | :--- | :--- |
| **0. Spec** | `/standards:s0-spec` | New project, module, or big change | Author or update technical specs in `docs/spec/`. |
| **1. Roadmap** | `/standards:s1-roadmap` | Spec too large for a single PR | Partition `docs/spec/` into vertical slices on an integration branch. |
| **2. Issue** | `/standards:s2-issue` | Each PR (standalone or slice) | Draft strict, spec-driven issues. |
| **3. Implement** | `/standards:s3-implement` | Every PR | Implement features/fixes with spec sync & tests. |
| **4. Docs** | `/standards:s4-docs` | Before release | Audit docs for tone and factual accuracy. |
| **5. Audit** | `/standards:s5-audit` | Before release | Read-only pre-release readiness checklist. |
| **6. Release** | `/standards:s6-release` | When cutting a tag | Prepare changelog/manifests and tag default branch. |

### Model selection

Use **Orchestrator** as your default across the lifecycle (`agy` `>= 1.5.17`)—Antigravity natively pairs a reasoning planner with a fast executor, resolves eligible models from your account automatically, and ships with tuned planner/executor defaults.

- **Inspect or customize:** Adjust Orchestrator roles and per-role effort inside `/model` (`Tab` / `Shift+Tab` in `agy`). `/effort` and `--effort` apply only to standalone models and are ignored by Orchestrator.
- **Reset to Antigravity defaults:** `agy` persists only non-default overrides in `~/.gemini/antigravity-cli/settings.json`; remove the `"orchestrator"` key to fall back to Antigravity's current defaults (useful after upgrading `agy`, since upgrades preserve saved overrides).
- **Standalone overrides:** Switch to a single fast model with `--effort low` only if you want minimum latency for mechanical steps (`s5-audit`, `s6-release`), or pass `--settings <file>` for reproducible headless (`agy -p`) runs.

See the [Antigravity models guide](https://antigravity.google/docs/models) and [CLI reference](https://antigravity.google/docs/cli/reference) for current options and flags.

### Usage indicators

`agy` hides usage telemetry by default (`"usageIndicators": []`). Enable it in `/config` (or `~/.gemini/antigravity-cli/settings.json`) to keep sessions sharp and avoid surprise rate limits:

| Indicator (`usageIndicators`) | Recommended | How to use it |
| :--- | :--- | :--- |
| **Context window** (`"context"`) | On | Reset with `/clear` (alias `/new`) at task boundaries or before usage climbs past **~50%**—threads crowded with build logs and old diffs degrade adherence. Because intent lives in `docs/spec/` and `.issue-draft.md`, starting fresh is cheap; use `/compact` only mid-task when you cannot reset yet. |
| **Model quota** (`"quota"`) | On | Catch runaway tool/test loops early (a sudden drop signals the agent is spinning) and check headroom before starting a large refactor or audit. |
| **Quota reset time** (`"reset"`) | Off *(enable when low)* | Keep the status line uncluttered during normal work; toggle on when quota drops below **~30%** to decide whether to pause for a nearby reset or batch remaining prompts. |

---

## Multi-stack domain rule routing

Always-on [`fragments/stack-routing.md`](fragments/stack-routing.md) (imported by [`rules/GEMINI.md`](rules/GEMINI.md)) inspects the current working directory (`CWD`) during planning, issue drafting, implementation, and auditing to load the matching standard:

- **Go**: Triggered by `go.mod` $\rightarrow$ enforces [standards/go.md](standards/go.md) (`go test -race ./...`, `go vet ./...`).
- **Python**: Triggered by `pyproject.toml` / `setup.py` / `requirements.txt` $\rightarrow$ enforces [standards/python.md](standards/python.md) (`ruff check .`, `ruff format --check .`, `mypy` / `pyright`, `pytest`).
- **Java**: Triggered by `pom.xml` / `build.gradle` / `build.gradle.kts` $\rightarrow$ enforces [standards/java.md](standards/java.md) (`./mvnw test` / `./gradlew check`).
- **Rust**: Triggered by `Cargo.toml` $\rightarrow$ enforces [standards/rust.md](standards/rust.md) (`cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo test --workspace --locked`).
- **Rust GUI utility**: Triggered by pure-Rust GUI dependencies (`iced`, `egui`/`eframe`, `slint`, `dioxus`, `gpui`, `gtk4`) or `*.slint` $\rightarrow$ layers [standards/rust-ui.md](standards/rust-ui.md) on top of [standards/rust.md](standards/rust.md).
- **Embedded C/C++**: Triggered by `CMakeLists.txt` / `platformio.ini` / `Kconfig` / `*.ld` / `Makefile` (firmware) $\rightarrow$ enforces [standards/embedded.md](standards/embedded.md) (deterministic memory, fixed-width types, ISR safety).
- **Shell / Bash**: Triggered by `*.sh` / `*.bats` / `.bashrc.d/` / `bin/` $\rightarrow$ enforces [standards/shell.md](standards/shell.md) (`kebab-case` public interfaces, `shellcheck`, `bats`).

To add a new stack (e.g. TypeScript, C#), create `standards/<stack>.md` and add one row to `fragments/stack-routing.md`.

---

## Configuring Antigravity (`agy`)

`agy-standards` is packaged as a native Antigravity plugin (`plugin.json`).

- **Install from GitHub (`agy` `>= 1.5.11`):**

  ```bash
  agy plugin install https://github.com/bvarnai/agy-standards
  ```

- **Install from a local clone (symlink):** Linking the repository into `~/.gemini/config/plugins/` registers both the global rules (`rules/`) and all lifecycle skills (`skills/`) with a single directory symlink:

  ```bash
  mkdir -p ~/.gemini/config/plugins
  ln -sfn "<path-to-agy-standards>" ~/.gemini/config/plugins/standards
  ```

  *(Note: When running `agy` in another workspace, the terminal sandbox does not mount the symlink target, so shell commands like `ls` cannot traverse `~/.gemini/config/plugins/standards`. Antigravity's native file-reading tool still resolves the symlink normally.)*

---

## 🤖 AI Disclosure

![AI Assisted](https://img.shields.io/badge/AI-Assisted-blue?style=flat-square)

This project was developed with the assistance of AI tools. All AI-generated code has been reviewed, tested, and manually refined.
