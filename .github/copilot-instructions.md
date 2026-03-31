# Multi-State Launcher — Workspace Instructions

## Project Overview

**multi-state-launcher** is a bash script utility that executes different commands based on rapid successive invocations. A single keybinding can control multiple functions (e.g., media player controls) through click counting and debouncing.

**Key Files:**
- `msl` — Main bash script (executable)
- `README.md` — Architecture and usage documentation

## Architecture & Design

### How It Works
The script uses a file-based counter (`/tmp/script_count`) to track rapid invocations within a 0.3-second debounce window:
1. Each invocation increments the counter
2. The script sleeps and checks if more invocations occurred
3. Only the final invocation (where count matches file state) executes the action
4. Actions are mapped by invocation count (1→play-pause, 2→next, 3→previous)

**Integration:** Currently uses `playerctl` for media control but is easily adaptable to other command-line tools.

## Development Guidelines

### Before Making Changes
- **Read** [README.md](../../README.md) for the complete technical explanation
- **Test** changes with rapid sequential invocations to verify debouncing behavior
- **Consider** the 0.3-second window when adjusting timing

### Common Tasks

**Adding a new action state:**
- Extend the `case` statement in lines 15–22 of `msl`
- Map to the new count threshold (4, 5, etc.)
- Document the new action in README.md

**Changing the delay/debounce window:**
- Modify the `delay` variable (line 3)
- Test with various invocation patterns to ensure reliability

**Adapting for different commands:**
- Replace `playerctl` calls with your preferred command-line tool
- Maintain the same state-based branching pattern

### Testing
```bash
# Quick test (requires playerctl)
./msl
./msl  # Click twice rapidly
./msl  # Click three times

# Debug: watch counter increments
watch cat /tmp/script_count
```

## Project Conventions

- **Bash style:** POSIX-compatible where possible for portability
- **State management:** Temporary files stored in `/tmp/` (auto-cleaned after execution)
- **Error handling:** Minimal — assumes required tools (`playerctl`) are installed
- **Configuration:** Hardcoded `delay` value; consider externalizing for reusability

## Future Improvements (Ideas)
- Configuration file for custom action mappings
- Support for alternative command runners (not just `playerctl`)
- Persistent state option (alternative to `/tmp/`)
- Timeout recovery mechanism for edge cases

## Quick Links
- [README.md](../../README.md) — Full technical documentation
- [msl script](../../msl) — Source code
