#!/bin/bash

msl_action_map_get() {
    local count="$1"
    
    if [ "$count" -lt 1 ] || [ "$count" -gt ${#MSL_ACTIONS[@]} ]; then
        echo ""
        return 1
    fi
    
    local index=$((count - 1))
    echo "${MSL_ACTIONS[$index]}"
    return 0
}

msl_action_map_is_valid() {
    local count="$1"
    
    if [ "$count" -lt 1 ] || [ "$count" -gt ${#MSL_ACTIONS[@]} ]; then
        return 1
    fi
    
    return 0
}

msl_action_map_get_or_default() {
    local count="$1"
    local default_cmd="$2"
    
    local cmd=$(msl_action_map_get "$count")
    
    if [ -z "$cmd" ]; then
        if [ -n "$default_cmd" ]; then
            echo "$default_cmd"
            return 0
        fi
        return 1
    fi
    
    echo "$cmd"
    return 0
}

msl_action_map_count_actions() {
    echo ${#MSL_ACTIONS[@]}
}
