# Rust GUI utility engineering standards

These standards apply to cross-platform pure-Rust GUI utilities whenever `Cargo.toml` depends on a Rust GUI toolkit (e.g., `iced`, `egui`/`eframe`, `slint`, `dioxus`, `gpui`, `gtk4`) or `*.slint` files are present. They layer on top of [`rust.md`](./rust.md), which remains the core Rust baseline.

## Architecture & UI/core separation
1. **Workspace split & headless core**:
   - Keep domain logic, OS adapters, persistence, and application state machines in a GUI-free crate (`crates/<app>-core`) with zero GUI toolkit dependencies, keeping the UI crate (`crates/<app>-ui` / binary) thin: render view state and translate user input into typed actions or messages.
   - When the utility also exposes a headless CLI, share the same core crate and configuration schema across both entry points rather than duplicating logic.
2. **Unidirectional state & non-blocking UI thread**:
   - Drive UI state transitions through explicit typed messages/commands (MVU in `iced`, state + command queues in `egui`, model bindings/callbacks in `Slint`, signals/actions in `Dioxus`) rather than mutating shared `Arc<Mutex<_>>` state directly inside paint or view callbacks.
   - Keep the UI/event-loop thread strictly non-blocking: offload all filesystem I/O, network calls, subprocesses, and heavy compute to background workers or an async runtime communicating over bounded channels, surfacing progress, cancellation, and typed errors back to the view.
3. **Cross-platform OS paths, persistence & lifecycle**:
   - Resolve configuration, data, and cache paths using OS conventions (e.g., **[`directories`](https://docs.rs/directories)** — XDG on Linux, `%APPDATA%`/`%LOCALAPPDATA%` on Windows, `Application Support` on macOS) and compose paths with `PathBuf` rather than hardcoded separators or `~` assumptions.
   - Persist settings and window state atomically (temp file in target directory + rename) with an explicit schema version and forward-safe defaults so older or corrupted configs recover cleanly instead of crashing startup.
   - Isolate single-instance locks, system tray/background lifecycle, autostart, and OS notifications behind platform-adapter traits with deterministic shutdown hooks that flush pending state on window close or `SIGTERM`.

## UX discipline, ergonomics & failure handling
1. **Error surfacing & crash hygiene**:
   - Never silently drop background errors or panic on malformed user input or external files: map domain errors to actionable UI feedback (inline validation, dismissible banner/toast, or error dialog) while logging full diagnostic context via `tracing` to a bounded log file or `stderr`.
   - Install a startup panic hook so unexpected crashes flush diagnostics cleanly rather than vanishing silently on Windows GUI subsystem builds (`windows_subsystem = "windows"`).
2. **Platform ergonomics & energy hygiene**:
   - Respect OS conventions across Windows, Linux, and macOS: HiDPI/fractional scaling, system light/dark theme detection (with optional user override), OS modifier keys (`Ctrl` vs. `Cmd`), keyboard navigation/shortcuts, and native file/folder pickers (e.g., **[`rfd`](https://docs.rs/rfd)**) where supported.
   - Prefer event-driven invalidation over continuous idle repaint or polling loops so background utilities stay energy-conscious.

## Verification, cross-platform CI & packaging
1. **Headless state & UI harness tests**:
   - Test state reducers, message flows, validation, config migrations, and worker-channel orchestration headlessly under `cargo test` with no display server (`DISPLAY`/`WAYLAND_DISPLAY`), injecting fakes for dialogs, filesystem, and OS services.
   - Add targeted smoke or snapshot tests for critical screens using the toolkit's headless test harness (e.g., `egui_kittest`, `iced_test`, `i-slint-backend-testing`) where available.
2. **Cross-platform CI & reproducible packaging**:
   - Verify formatting, Clippy, and tests across target OS runners (`windows-latest`, `ubuntu-latest`, and `macos-latest` when targeted) in CI, documenting required Linux system libraries (`pkg-config`, Wayland/X11/GTK dev packages) in `README.md`.
   - Keep release artifacts reproducible with a committed `Cargo.lock`, platform metadata/icons/manifests, checksums, and deterministic bundling (e.g., `cargo-dist` or dedicated OS packaging workflows).
