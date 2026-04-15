#!/bin/bash

msl_counter_init() {
    local state_file="$1"
    
    # Reject symlinks to prevent symlink attacks in /tmp
    if [ -L "$state_file" ]; then
        echo "Error: State file is a symlink (possible attack): $state_file" >&2
        return 1
    fi
    
    if [ ! -f "$state_file" ]; then
        # Create with restrictive permissions (owner-only read/write)
        (umask 077 && echo "0" > "$state_file") 2>/dev/null || {
            echo "Error: Cannot create state file: $state_file" >&2
            return 1
        }
    fi
    
    return 0
}

msl_counter_read() {
    local state_file="$1"
    
    if [ ! -f "$state_file" ]; then
        echo "0"
        return 0
    fi
    
    cat "$state_file" 2>/dev/null || echo "0"
}

msl_counter_increment() {
    local state_file="$1"
    
    # Reject symlinks to prevent symlink attacks in /tmp
    if [ -L "$state_file" ]; then
        echo "Error: State file is a symlink (possible attack): $state_file" >&2
        return 1
    fi
    
    local current=$(msl_counter_read "$state_file")
    local next=$((current + 1))
    
    echo "$next" > "$state_file" 2>/dev/null || {
        echo "Error: Cannot write to state file: $state_file" >&2
        return 1
    }
    
    echo "$next"
}

msl_counter_is_final() {
    local state_file="$1"
    local invocation_count="$2"
    local current=$(msl_counter_read "$state_file")
    
    [ "$invocation_count" -eq "$current" ] && return 0 || return 1
}

msl_counter_cleanup() {
    local state_file="$1"
    
    rm -f "$state_file" 2>/dev/null || {
        echo "Warning: Failed to clean up state file: $state_file" >&2
        return 1
    }
    
    return 0
}
