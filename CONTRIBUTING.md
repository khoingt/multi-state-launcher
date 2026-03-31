# Contributing to MSMC

Thank you for your interest in contributing! This document outlines the development process, code standards, and testing requirements.

## Getting Started

### Prerequisites
- CMake 3.15 or later
- C++17 compliant compiler (GCC 7+, Clang 5+, MSVC 2019+)
- gtest development files (optional for testing)
- clang-tidy and clang-format (optional for code quality)

### Building Locally

```bash
git clone https://github.com/yourusername/msmc.git
cd msmc
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Debug -DBUILD_TESTS=ON
make
make test
```

### Pre-commit Setup (Recommended)

```bash
cd .git/hooks
cat > pre-commit << 'EOF'
#!/bin/bash
set -e
cd "$(git rev-parse --show-toplevel)"
clang-format --dry-run -i src/*.cpp include/msmc/*.h tests/*.cpp
clang-tidy src/*.cpp -- -Isrc -Iinclude
echo "Pre-commit checks passed!"
EOF
chmod +x pre-commit
```

## Development Workflow

### 1. Create an Issue First

Before starting work, please create an issue describing:
- What you're fixing/implementing
- Why it's needed
- Proposed approach

This allows discussion before major effort.

### 2. Make Your Changes

**Branch naming**:
- Feature: `feature/description` (e.g., `feature/config-file-support`)
- Bugfix: `bugfix/issue-description` (e.g., `bugfix/stale-lock-cleanup`)
- Docs: `docs/topic` (e.g., `docs/api-reference`)

**Commit messages**: Clear, descriptive, reference issue numbers
```
Fix race condition in state increment (#42)

- Add atomic counter increment via fcntl locking
- Add unit tests for concurrent access
- Fixes #42
```

### 3. Code Standards

#### C++ Style Guide

We follow the **LLVM style guide** (enforced by `.clang-format` and `.clang-tidy`):

```cpp
// Namespaces - no indentation
namespace msmc {

// Classes - CamelCase
class StateManager {
public:
    // Methods - camelCase
    Result<uint32_t> increment();
    
private:
    // Members - snake_case with trailing underscore
    std::string lock_file_path_;
    uint32_t counter_;
};

} // namespace msmc
```

**Naming conventions**:
- Classes/Structs: `CamelCase`
- Functions/Methods: `camelCase`
- Constants: `UPPER_CASE`
- Variables: `snake_case`
- Private members: `snake_case_`

**No magic numbers**: Extract to named constants
```cpp
// Bad
std::this_thread::sleep_for(std::chrono::milliseconds(300));

// Good
constexpr uint32_t TIMEOUT_MS = 300;
std::this_thread::sleep_for(std::chrono::milliseconds(TIMEOUT_MS));
```

**Error handling**: Use Result<T>, never silent failures
```cpp
// Bad
playerctl_path_ = findPlayerctl().value();  // Crashes if not found

// Good
auto result = findPlayerctl();
if (!result.ok()) {
    return Result<std::string>(result.error());
}
playerctl_path_ = result.value();
```

#### Code Quality Checks

All PRs must pass:

1. **Formatting**: `clang-format --dry-run -i src/*.cpp include/*.h tests/*.cpp`
2. **Static analysis**: `clang-tidy src/*.cpp -- -Isrc -Iinclude` (zero new warnings)
3. **Build warnings**: `cmake .. && make` with `-Wall -Wextra -Werror`
4. **Unit tests**: `ctest` with >85% code coverage for core classes

### 4. Testing Requirements

#### Unit Tests

Write tests **before** or **with** your code (TDD mindset):

```cpp
// In tests/state_manager_test.cpp
#include <gtest/gtest.h>
#include "msmc/state_manager.h"

TEST(StateManager, IncrementAdvancesCounter) {
    msmc::StateManager state;
    auto result = state.increment();
    EXPECT_TRUE(result.ok());
    EXPECT_EQ(result.value(), 1);
}

TEST(StateManager, CleanupRemovesFiles) {
    msmc::StateManager state;
    state.increment();
    auto result = state.cleanup();
    EXPECT_TRUE(result.ok());
    // Verify files removed (use mock filesystem in real tests)
}
```

**Coverage requirements**:
- Core classes (StateManager, MediaController): >85%
- main.cpp: >70% (orchestration, less critical)
- Overall: >85% target

**Run tests with coverage**:
```bash
cd build
cmake .. -DCODE_COVERAGE=ON
make
make coverage      # Generates coverage_report/index.html
```

#### Integration Tests

For substantial features, add integration tests:

```bash
# tests/integration_test.sh - mock playerctl and test rapid invocations
```

### 5. Documentation

#### Code Comments

- **"Why" not just "what"**: Comments explain design decisions, not obvious code
```cpp
// Good: Explains intent
// Use fcntl locking to detect concurrent invocations atomically.
// Sleep-based polling keeps compatibility with bash version.
Result<uint32_t> increment();

// Bad: Obvious from code
// Read counter from file
Result<uint32_t> getCount();
```

#### Architecture Changes

For significant architectural changes, add an **Architecture Decision Record** (ADR):
- File: `docs/adr/ADR-NNN-descriptive-name.md`
- Number sequentially (ADR-001, ADR-002, etc.)
- Include: Context, Decision, Rationale, Consequences, Future evolution

See [docs/adr/ADR-001-state-management.md](docs/adr/ADR-001-state-management.md) for template.

#### User Documentation

If adding features, update:
- `README.md` — usage examples
- `docs/ARCHITECTURE.md` — if design changes
- `CHANGELOG.md` — new features in unreleased section

### 6. PR Submission Checklist

Before submitting a PR:

- [ ] Code follows style guide (run `clang-format`, `clang-tidy`)
- [ ] Builds with no warnings: `cmake .. && make`
- [ ] All tests pass: `ctest`
- [ ] Code coverage >85%: `make coverage`
- [ ] New tests added for new functionality
- [ ] Commit messages are clear and reference issues
- [ ] `CHANGELOG.md` updated if user-facing change
- [ ] No unrelated changes in PR (one feature per PR)

### 7. Review Process

1. **Automated checks**: CI runs (GitHub Actions)
   - Build with `-Wall -Wextra -Werror`
   - clang-format check
   - clang-tidy check
   - Unit tests with coverage >85%
   - Integration tests

2. **Code review**: Maintainer reviews for:
   - Design clarity
   - Adherence to style guide
   - Test coverage adequacy
   - Documentation completeness
   - Performance implications

3. **Merge**: PR merged after approval + all checks passing

## Release Process

### Version Bumping

Update **single source of truth** in `CMakeLists.txt`:

```cmake
project(msmc
    VERSION 0.2.0    # Bump here
    ...
)
```

Version propagates to:
- Binary: `msmc --version`
- Headers: `include/msmc/version.h`
- Packages: CMake config files

### Changelog Entry

Add to top of `CHANGELOG.md` before release:

```markdown
## [0.2.0] - 2026-04-15

### Added
- Configuration file support via $XDG_CONFIG_HOME/msmc/config.toml
- --verbose flag for debug logging

### Fixed
- Race condition in counter increment with >10 concurrent processes

### Changed
- Timeout now configurable (was hardcoded 300ms)
```

## Troubleshooting

### Build issues

**"CMake not found"**: Install CMake >= 3.15
```bash
sudo apt install cmake  # Debian/Ubuntu
brew install cmake      # macOS
```

**"C++17 not supported"**: Use newer compiler
```bash
gcc --version  # Need GCC 7+
# Or upgrade via: apt install g++-9 (or newer)
```

**"gtest not found"**: Install or let CMake fetch it
```bash
# Either install system gtest:
sudo apt install libgtest-dev

# Or disable tests:
cmake .. -DBUILD_TESTS=OFF
```

### Testing issues

**"Coverage not generated"**: Install lcov
```bash
sudo apt install lcov
cmake .. -DCODE_COVERAGE=ON
make coverage
```

**"clang-tidy errors"**: Check `.clang-tidy` config, review findings
```bash
clang-tidy src/example.cpp -- -Isrc -Iinclude 2>&1 | head -20
```

## Questions?

- Open an issue on GitHub
- Check existing issues/PRs
- Read the [ARCHITECTURE.md](ARCHITECTURE.md) guide
