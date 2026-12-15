# Rust engineering standards

These standards apply to Rust CLIs, tools, libraries, and backend services whenever `Cargo.toml` is present in the workspace.

## Architecture & crate boundaries
1. **Binary/library split, shallow modules & inward layering**:
   - Keep `src/main.rs` minimal: parse arguments, initialize logging/`tracing` and signal handlers, invoke library entry points, and map the result to `std::process::ExitCode`.
   - Place application and domain logic in `src/lib.rs` (or workspace crates) so core behavior tests without spawning processes; never call `std::process::exit` or panic inside library/domain code.
   - Follow the **[Google Rust Style Guide](https://google.github.io/styleguide/rustguide.html)** layout preference: keep module trees shallow (1–2 levels) rather than deeply nested, and split large boundaries into workspace crates (`crates/<name>`) with inward dependency direction: pure domain types and errors (`domain`, `error`) <- infrastructure adapters <- CLI or transport wiring (`cli`, `http`).
2. **Traits, streams & minimal dependencies**:
   - Define narrow consumer-boundary traits (`Runner`, `Store`, `Clock`) strictly for generics (`impl Trait`), runtime polymorphism (`dyn Trait`), or extension traits—never purely to namespace or organize code.
   - Accept `impl Read` / `impl Write` (`stdin`, `stdout`, `stderr`) in CLI handlers rather than hardcoding `println!`/`eprintln!`. Reserve `stdout` for primary output, machine-readable payloads (`JSON`/`TOML`), and `--help`/`--version`; route logs, progress, warnings, and errors to `stderr` (respecting `NO_COLOR` and `TERM=dumb`).
   - Stay sync-first with `std`; adopt **[Tokio](https://tokio.rs/)** and **[`tracing`](https://docs.rs/tracing)** only when concurrent async I/O warrants it. Add focused crates (**[`clap`](https://docs.rs/clap)**, **[`serde`](https://serde.rs/)**) only when `std` falls short, disabling unused default features (`default-features = false`).
3. **Manifests, edition & build metadata**:
   - Target the **Rust 2024 edition** and declare `rust-version` (MSRV), SPDX `license`, and workspace `[lints]` in `Cargo.toml`; commit `Cargo.lock` for binaries and applications (omit for pure published libraries).
   - Read runtime version from `env!("CARGO_PKG_VERSION")` (optionally enriched via `build.rs` for VCS metadata) rather than duplicating version strings in source.

## Code discipline, safety, errors & concurrency
1. **Style, ownership & `unsafe` policy**:
   - Follow the **[Google Rust Style Guide](https://google.github.io/styleguide/rustguide.html)**, **[Rust API Guidelines](https://rust-lang.github.io/api-guidelines/)**, and canonical `rustfmt`. Forbid glob imports (`use foo::*;`) in production code and write `///` rustdoc comments (including `# Errors` / `# Panics` / `# Safety`) on public items.
   - Favor unique ownership and borrowing (`&str`, `&[T]`, `&Path`) over defaulting to `Rc`/`Arc` or unnecessary `.clone()`; model domain states and invariants with newtypes, `enum`s, and typestate instead of raw primitives or boolean flags.
   - Enforce `#![forbid(unsafe_code)]` at the crate root by default. Where FFI or verified hot paths require `unsafe`, isolate it in a dedicated small module or crate with `#![deny(unsafe_op_in_unsafe_fn)]`, document every `unsafe` block with a `// SAFETY:` invariant comment and every `unsafe fn` with `# Safety`, and verify under **[Miri](https://github.com/rust-lang/miri)** when feasible.
2. **Errors, panics & CLI exit codes**:
   - Use **[`thiserror`](https://docs.rs/thiserror)** for structured, typed domain and library errors; reserve **[`anyhow`](https://docs.rs/anyhow)** (with `.context(...)`) strictly for binary/CLI top-level boundaries.
   - Prohibit `std::panic::catch_unwind` as control flow in first-party code. Deny `.unwrap()`, `.expect()`, `dbg!()`, and `todo!()` in production paths via `[lints.clippy]` (`unwrap_used = "deny"`, `expect_used = "deny"`, `dbg_macro = "deny"`, `todo = "deny"`), permitting them in `#[cfg(test)]` and `tests/` (or a narrow `#[expect(clippy::expect_used, reason = "...")]` when a proven invariant is unavoidable).
   - Map domain errors deterministically to POSIX exit codes at the CLI boundary: `0` (success), `1` (general runtime error), `2` (usage/CLI parse error), domain-specific `3–N` codes where specified, and `130` (`SIGINT`/`SIGTERM` cancellation).
3. **Resources, concurrency & subprocesses**:
   - Rely on RAII (`Drop`) for deterministic cleanup and perform atomic file updates via a temp file in the target directory + rename (`tempfile::NamedTempFile::persist`). Never block async worker threads with synchronous I/O or CPU work (`spawn_blocking` or stay sync).
   - Bound spawned threads and tasks with scoped threads (`std::thread::scope`), channels, or structured cancellation tokens and explicit I/O timeouts.
   - Isolate subprocesses behind a trait boundary using `Command` directly without an intermediate shell (`sh -c` / `cmd /C`), sanitize child environments (`LC_ALL=C`, non-interactive flags), pass `--` before positional paths/refs, and inspect `ExitStatus` explicitly.

## Verification & testing standards
1. **Unit & contract tests**:
   - Co-locate fast unit tests in `#[cfg(test)] mod tests` against injected trait fakes/stubs; place public API and black-box CLI contract tests under `tests/`.
2. **Isolated integration tests & determinism**:
   - Isolate filesystem and CLI tests using **[`tempfile`](https://docs.rs/tempfile)** (`TempDir`) and **[`assert_cmd`](https://docs.rs/assert_cmd)** with sanitized environment overrides (`HOME`, `XDG_CONFIG_HOME`, tool config vars) so tests never read or mutate host user state.
   - Inject clocks or channels rather than using `std::thread::sleep` for synchronization.
3. **Static analysis, supply chain & CI parity**:
   - Require zero formatting diffs (`cargo fmt --all -- --check`), zero lint warnings (`cargo clippy --workspace --all-targets -- -D warnings`), and passing tests (`cargo test --workspace --locked`, or **[`cargo-nextest`](https://nexte.st/)** when configured).
   - Enforce advisory and license checks (**[`cargo-audit`](https://rustsec.org/)** / **[`cargo-deny`](https://embarkstudios.github.io/cargo-deny/)**) and MSRV verification in CI when configured.
