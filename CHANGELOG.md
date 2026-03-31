# Changelog

All notable changes to MSMC will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Planned
- Configuration file support via `$XDG_CONFIG_HOME/msmc/config.toml`
- Verbose logging with `--verbose` flag
- DBus backend support
- systemd user service integration
- macOS/Windows platform support

## [0.1.0] - 2026-03-31

### Added
- Initial C++ rewrite of bash media controller
- Multi-invocation state tracking via fcntl file locking
- MediaController abstraction for playerctl integration
- Unit test suite with >85% coverage
- Comprehensive documentation (ARCHITECTURE.md, ADRs)
- CMake build system with code quality checks
- `--version` and `--help` flags
- Explicit error handling using Result<T> type
- Pre-commit hook templates
- Zero external runtime dependencies

### Changed
- Migrated from bash to C++17 for better maintainability
- Replaced sleep-based bash polling with fcntl-based C++ locking (more robust)
- Enhanced error messages with user-friendly troubleshooting hints

### Fixed
- N/A (initial release)

### Security
- All subprocess calls validated and escaped
- Explicit permission checking on file operations
- No privilege escalation

## Version history before C++ rewrite

### [Bash] - Original
- Simple 23-line bash script
- Counter tracking in /tmp/script_count
- Sleep-based multi-invocation detection
- Basic playerctl integration
- No error handling, silent failures

---

## Versioning Scheme

- **MAJOR**: Breaking changes to CLI or behavior
- **MINOR**: New features, backwards-compatible
- **PATCH**: Bug fixes

## Release checklist

- [ ] Update version in CMakeLists.txt
- [ ] Update CHANGELOG.md with new version
- [ ] Verify all tests pass: `ctest`
- [ ] Verify code coverage >85%: `make coverage`
- [ ] Run clang-tidy, clang-format checks
- [ ] Tag commit: `git tag v0.1.0`
- [ ] Build release binary: `cmake -DCMAKE_BUILD_TYPE=Release && make`
- [ ] Test installation: `sudo make install && which msmc`
