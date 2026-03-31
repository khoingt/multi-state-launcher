# Multi-State Launcher (msl)

## Overview

`msl` is a small bash script that runs different commands based on how many times the script is executed in quick succession. It enables **multi-state button behavior** — a single keybind can toggle between different actions with rapid successive presses.

## How It Works

### Core Mechanism

#### 1. Counter Tracking (lines 2-8)
- Stores an execution count in `/tmp/script_count`
- Each run increments the counter by 1
- Creates the file with 0 if it doesn't exist

#### 2. Debounce Delay (line 10)
- Sleeps for 0.3 seconds to allow multiple rapid executions to accumulate
- During this window, the count keeps incrementing

#### 3. State Detection (lines 12-14)
- Checks if the current execution's count matches the final count in the file
- Only the **last execution** within the time window will see matching counts (because newer executions increment the counter again)
- This acts as a detector for "no more launches coming"

#### 4. Conditional Action (lines 15-22)
- If count matches, it cleans up and executes a `playerctl` command based on the final count:
  - **1st click** → `play-pause` (toggle playback)
  - **2nd click** → `next` (skip to next track)
  - **3rd click** → `previous` (go to previous track)
  - **4+** → `play-pause` (wraps back to first action)

## Use Case

This is perfect for remapping a single key to control multiple functions without UI menus (e.g., media controls). Press once to play/pause, twice to skip forward, three times to go back.

## Technical Details

**Temporary State File:** `/tmp/script_count` (cleaned up after execution)

**Debounce Window:** 0.3 seconds (configurable via `delay` variable)

**Command Integration:** Uses `playerctl` for media control (can be easily adapted for other command-line tools)
