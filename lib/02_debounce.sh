#!/bin/bash

msl_debounce_wait() {
    local delay="$1"
    
    sleep "$delay" 2>/dev/null || {
        echo "Error: Invalid sleep duration: $delay" >&2
        return 1
    }
    
    return 0
}

msl_debounce_is_settled() {
    local state_file="$1"
    local current_count="$2"
    local settled_count=$(msl_counter_read "$state_file" 2>/dev/null || echo "0")
    
    [ "$current_count" -eq "$settled_count" ] && return 0 || return 1
}

msl_debounce_get_final_count() {
    local state_file="$1"
    
    msl_counter_read "$state_file"
}
