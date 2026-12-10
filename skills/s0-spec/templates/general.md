# General technical specification templates

Use **Template A (`docs/spec/global.md`)** for system-wide architecture, shared contracts, and cross-cutting invariants, and **Template B (`docs/spec/<module>.md`)** for individual components, subsystems, services, or libraries.

Omit any optional section whose `Include when:` condition does not apply—never emit placeholder `"N/A"` sections.

---

## Template A: Global system specification (`docs/spec/global.md`)

```markdown
# Global technical specification: <project-name>

## Core sections (always included)

### 1. System overview & scope
- **Purpose & actors:** concise summary of what the system does, primary actors/components, and the high-level flow (use a Mermaid sequence or flowchart diagram when multiple components interact).
- **Non-goals / out of scope:** explicit boundaries so implementers do not overbuild.

### 2. Public interface / protocol contract
- **External boundaries:** public APIs, wire/framing protocols, exported library surface, HTTP/RPC endpoints, or UI/CLI entrypoints.
- **Validation & encoding rules:** input constraints, wire/data formats, versioning, and compatibility guarantees.

### 3. Error taxonomy & failure modes

| Error category / code | Semantic meaning | Common triggers | Visible behavior & cleanup |
| :--- | :--- | :--- | :--- |
| `<CategoryError>` | ... | ... | Error surface, state rollback, resource release. |

### 4. Invariants
State **Always** / **Never** architectural, data-integrity, and safety rules (e.g., *Always release hardware/file handles in a cleanup path; never write secrets to logs or disk*).

### 5. Edge cases & boundary conditions
- Boundary inputs, empty/missing state, partial failure, idempotency on retry, and timeout/abort behavior.

---

## Optional sections (omit when not applicable)

### Module / component registry
*Include when:* the repository splits across multiple subsystems, packages, or runtime targets.

| Component / module | Target location | Spec file | Core responsibility |
| :--- | :--- | :--- | :--- |
| `<name>` | `<path/or/package>` | `<name>.md` | Concise summary of module responsibility. |

### Runtime environment & configuration
*Include when:* the system depends on specific host platforms/runtimes, environment variables, or configuration files.
- **Supported runtimes & dependencies:** OS, language/runtime versions, external services, or hardware targets.
- **Configuration & precedence:** resolution order (e.g., flags -> env vars -> config file -> defaults), schema, and validation rules.

### State machine & lifecycle
*Include when:* the system or primary workflow has explicit runtime states, sessions, or UI flows.
- **States & transitions:** valid states, triggering events, transition side effects, and terminal/reset behavior.

### Execution boundaries, ports & concurrency
*Include when:* domain logic is isolated behind interfaces/HAL or coordinates threads, async tasks, IPC, or ISRs.
- **Dependency direction & ports:** entrypoint and narrow adapter interfaces (`Repository`, `Transport`, `Clock`, `HAL`) enabling isolated unit testing.
- **Concurrency & resource safety:** locking, cancellation, signal handling, backpressure, or ISR/memory bounds.

### Data models & persistent storage
*Include when:* the system defines shared domain schemas or persists state to files, databases, or caches.
- **Schemas & ownership:** canonical domain types, serialization formats, and schema migration rules.
- **Storage & durability:** atomic writes, retention/expiry, and permissions (`0600`/`0755`).

### Security, privacy & platform constraints
*Include when:* the system handles secrets, cryptography, authentication, sandboxing, or strict OS/browser policies.
- **Threat & secret boundaries:** key/secret lifetime, trust boundaries, CSP/permission constraints, and accepted trade-offs.

### Visual / UX contract
*Include when:* GUI, web, mobile, or TUI ergonomics, layout, or design tokens are normative requirements.
- **Tokens & layout invariants:** palette, typography, sizing/accessibility constraints, and feedback cues.

### Verification strategy
*Include when:* verification spans multiple languages, golden test vectors, simulators, or hardware-in-the-loop setups.
- **Test tiers & fixtures:** unit, contract/vector, integration, and end-to-end verification boundaries.

### Legacy discrepancies & modernization decisions
*Include when:* reverse-engineering `/legacy` or reference code.
- **Legacy quirks & fixes:** fragile legacy behaviors replaced by the new design.
- **Identifier map:** renamed APIs, environment variables, config keys, and persisted formats.
```

---

## Template B: Component / module specification (`docs/spec/<module>.md`)

Keep component specs focused and scannable (~50–120 lines). Reference `docs/spec/global.md` rather than redefining shared protocols, models, error categories, or invariants:

```markdown
# Spec: <project-name> <module>

Shared contracts, error taxonomy, and global invariants are defined in [global.md](./global.md).

## 1. Scope & public boundary
- **Responsibility:** what this component owns and what it explicitly delegates.
- **Public interface:** exported APIs, endpoints, UI views, or CLI subcommands owned by this component, plus module-specific configuration/flags.

## 2. Prerequisites & platform constraints *(include when the component has host, OS, browser, or hardware preconditions)*
- **Required runtimes / adapters / permissions:** component-specific dependencies and environment constraints.
- **State assertions:** preflight invariants before execution begins.

## 3. Core execution flow & state machine
1. **Input & preflight validation:** validate inputs, config, and preconditions.
2. **Domain logic & ports:** state transitions, narrow adapter interfaces, and side effects.
3. **Completion & cleanup:** emitted outputs, resource release, and rollback/abort path.

## 4. Error handling & recovery

| Error category / code | Scenario | Emitted output / signal | Cleanup / side effects |
| :--- | :--- | :--- | :--- |
| `<CategoryError>` | ... | ... | Resource release, state reset. |

## 5. Edge cases & behavioral notes
- Idempotency, pre-existing state, interruption/cancellation cleanup, and platform quirks.

## 6. Black-box verification scenarios *(include when specifying non-trivial state flows or contracts)*

| Scenario ID | Given | When | Then (output, state, side effects) |
| :--- | :--- | :--- | :--- |
| `TC-01` | ... | ... | ... |
```
