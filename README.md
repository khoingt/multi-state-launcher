# Multi-State Launcher (msl)

## Overview

`msl` is a minimal bash script that executes different commands based on how many times it's invoked in rapid succession. It enables multi-state button behavior through a single keybinding that can trigger different actions with successive clicks.

## Quick Start

1. Copy the example config to your home directory:
```bash
mkdir -p ~/.config/msl
cp examples/config.media ~/.config/msl/config
```

2. Edit the config file to add your actions:
```bash
# ~/.config/msl/config
MSL_DELAY="0.3"
MSL_ACTIONS=(
    "your-command-1"
    "your-command-2"
    "your-command-3"
)
```

3. Test it:
```bash
./msl   # Executes action 1
./msl   # (click twice) Executes action 2
./msl   # (click three times) Executes action 3
```

## How It Works

### Core Mechanism

The script uses a simple file-based state counter with debouncing:

1. **Counter Tracking** - Each invocation increments `/tmp/msl_count`
2. **Debounce Window** - Script waits 0.3 seconds to accumulate rapid clicks
3. **Settling Detection** - Only the final invocation (where count matches file state) executes
4. **Action Mapping** - Count maps to action index (1=first action, 2=second, etc.)

### Example

- Click once, wait: Executes action 1
- Click, click, click within 0.3 seconds: Executes action 3
- Click 5 times: Executes action 1 (wraps to first action if count exceeds defined actions)

## Configuration

Configuration is loaded from `~/.config/msl/config` with this precedence:
1. CLI arguments (if implemented)
2. Config file variables
3. Environment variables (MSL_* prefix)
4. Hard-coded defaults

### Configuration Variables

- `MSL_DELAY` - Debounce window in seconds (default: 0.3)
- `MSL_STATE_FILE` - State file location (default: /tmp/msl_count)
- `MSL_ACTIONS` - Array of commands to execute, indexed by invocation count

### Example Configs

Several example configs are provided in the `examples/` directory:
- `config.media` - Media player controls using playerctl
- `config.volume` - Volume control using wpctl
- `config.brightness` - Brightness control using brightnessctl

## Architecture

The codebase is modularized for maintainability:

```
lib/
  00_config.sh        - Load and validate configuration
  01_counter.sh       - Manage invocation counter file
  02_debounce.sh      - Handle debounce timing logic
  03_executor.sh      - Execute commands with error handling
  04_action_mapper.sh - Map invocation count to command
  _loader.sh          - Source all lib modules
```

The main `msl` script acts as a thin orchestrator, delegating to library functions. This keeps the core logic simple and testable.

## Use Cases

Multi-state launcher works well for any command-line tool:
- **Media players** - Play/pause, next, previous
- **Volume control** - Up, down, mute
- **Brightness** - Increase, decrease, reset
- **System commands** - Lock screen, suspend, shutdown
- **Custom scripts** - Any executable command

## Technical Details

**State File:** `/tmp/msl_count` (auto-cleaned after execution)

**Debounce Window:** 0.3 seconds (configurable via MSL_DELAY)

**Error Handling:** Exit codes follow standard conventions (0=success, 1=error, 2=config error, 127=command not found)

**Dependencies:** Requires bash; specific actions depend on their commands (playerctl, wpctl, etc.)

## Customization

To add more actions, simply extend the MSL_ACTIONS array in your config:

```bash
MSL_ACTIONS=(
    "action-1-command"
    "action-2-command"
    "action-3-command"
    "action-4-command"
)
```

To change the debounce timing, adjust MSL_DELAY (in seconds) - shorter values allow faster clicks, longer values give more time for multiple invocations.
