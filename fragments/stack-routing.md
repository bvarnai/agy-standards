# Stack detection & domain rule routing

Whenever planning (`/plan`), designing, drafting issues or specs, implementing, or auditing code in a workspace, inspect the current working directory (`CWD`) and read the matching domain standard(s) before proceeding:

| Marker in CWD / root | Language / domain | Standard to read & enforce | Verification commands |
| :--- | :--- | :--- | :--- |
| `go.mod` | Go CLI / backend | [`standards/go.md`](../standards/go.md) | `go test -race ./...`, `go vet ./...` |
| `pyproject.toml`, `setup.py`, `requirements.txt` | Python CLI / backend | [`standards/python.md`](../standards/python.md) | `ruff check .`, `ruff format --check .`, `mypy` / `pyright`, `pytest` |
| `pom.xml`, `build.gradle`, `build.gradle.kts` | Java (JVM) | [`standards/java.md`](../standards/java.md) | `./mvnw test` / `./gradlew check` |
| `Cargo.toml` | Rust CLI / library / backend | [`standards/rust.md`](../standards/rust.md) | `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo test --workspace --locked` |
| `Cargo.toml` (GUI crates: `iced`, `egui`/`eframe`, `slint`, `dioxus`, `gpui`, `gtk4`), `*.slint` | Rust GUI utility | [`standards/rust.md`](../standards/rust.md) + [`standards/rust-ui.md`](../standards/rust-ui.md) | `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo test --workspace --locked` |
| `CMakeLists.txt`, `platformio.ini`, `Kconfig`, `*.ld`, `Makefile` (firmware) | Embedded C / C++ | [`standards/embedded.md`](../standards/embedded.md) | Target/host unit test runner, compiler zero-warning check |
| `*.sh`, `*.bats`, `.bashrc.d/`, `bin/` (shell scripts) | Shell / Bash | [`standards/shell.md`](../standards/shell.md) | `shellcheck <files>`, `bats <tests>` |

## Multi-stack projects & auxiliary scripts
1. **Subdirectory scoping**: If a project contains multiple primary stack markers (e.g., a Go backend with embedded C firmware in a subdirectory), scope the domain standard to the specific component being modified.
2. **Primary stack vs. layered & helper standards**: When a Go, Python, Java, Rust, or Embedded repository includes auxiliary shell scripts (`scripts/*.sh`, `bin/*`), the primary build marker (`go.mod`, `pyproject.toml`, `pom.xml`, `Cargo.toml`, `CMakeLists.txt`) governs overall project architecture while [`standards/shell.md`](../standards/shell.md) applies to shell files and `.bats` tests. Likewise, layered companion standards (such as [`standards/rust-ui.md`](../standards/rust-ui.md) on top of [`standards/rust.md`](../standards/rust.md)) apply together whenever both markers match.
3. **Unmatched stacks**: If no known marker matches, follow [`spec-driven.md`](./spec-driven.md) and confirm the primary test runner and linting commands with the user before editing code.
