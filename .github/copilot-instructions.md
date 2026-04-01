# Multi-State Launcher — Workspace Instructions

## Project Overview

**multi-state-launcher** (msl) is a generic bash utility that executes different commands based on rapid successive invocations. A single keybinding can control multiple functions through click counting and debouncing.

**Key Components:**
- `msl` — Main orchestrator script (executable, ~34 lines)
- `lib/` — Modular library functions for config, counter, debounce, execution, and action mapping
- `README.md` — Complete usage documentation
- `examples/` — Configuration examples for different use cases

## Architecture & Design

### How It Works
The script uses a file-based counter to track rapid invocations within a 0.3-second debounce window:
1. Each invocation increments the counter
2. The script sleeps 0.3 seconds to accumulate rapid clicks
3. Only the final invocation (where count matches file state) executes an action
4. Actions are mapped by invocation count (1→action 1, 2→action 2, etc.)

**Generic Design:** Not specific to media players - works with any command-line tool (brightnessctl, wpctl, custom scripts, etc.)

### Module Structure
```
lib/00_config.sh      - Load and validate configuration
lib/01_counter.sh     - Manage invocation counter file operations
lib/02_debounce.sh    - Handle debounce timing logic
lib/03_executor.sh    - Execute commands with error handling
lib/04_action_mapper.sh - Map invocation count to command
lib/_loader.sh        - Source all lib modules
```

## Development Guidelines

### Before Making Changes
- **Read** [README.md](../README.md) for usage and configuration
- **Test** changes with rapid sequential invocations to verify debouncing
- **Use** the test_msl.sh script to validate single, double, and triple clicks
- **Remember** the 0.3-second debounce window when adjusting timing

### Common Tasks

**Adding a new library function:**
- Add to appropriate module (or create new module if needed)
- Use `msl_` prefix for all functions to avoid conflicts
- Update msl script if new module is added

**Changing the debounce window:**
- Modify MSL_DELAY in config file (in seconds)
- Test with test_msl.sh to ensure reliability
- Shorter delays allow faster clicks; longer delays give more time for rapid invocations

**Extending action count:**
- Add entries to MSL_ACTIONS array in config file:
  ```bash
  MSL_ACTIONS=(
      "command-for-action-1"
      "command-for-action-2"
      "command-for-action-3"
      "command-for-action-4"  # Add new actions easily
  )
  ```

**Adapting for different tools:**
- Copy examples/config.* as template
- Replace commands with your tool (playerctl, wpctl, brightnessctl, etc.)
- No code changes needed - configuration only

### Testing
```bash
# Quick single-click test
./msl

# Run comprehensive debounce tests
bash test_msl.sh

# Test with custom config
export MSL_CONFIG="path/to/config"
./msl
```

### Configuration File Structure
Located at `~/.config/msl/config`:
```bash
MSL_DELAY="0.3"                  # Debounce window in seconds
MSL_STATE_FILE="/tmp/msl_count"  # State file location

# Define actions - map count to command
MSL_ACTIONS=(
    "command-for-1-click"
    "command-for-2-clicks"
    "command-for-3-clicks"
)
```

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
- [README.md](../README.md) — Full technical documentation
- [msl script](../msl) — Source code
