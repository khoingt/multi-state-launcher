#!/bin/bash

msl_load_config() {
    local config_file="${MSL_CONFIG:=$HOME/.config/msl/config}"

    MSL_STATE_FILE="${MSL_STATE_FILE:-/tmp/msl_count}"
    MSL_DELAY="${MSL_DELAY:-0.3}"
    MSL_ACTION_LIMIT=10
    
    if [ -z "${MSL_ACTIONS+x}" ]; then
        declare -g -a MSL_ACTIONS=()
    fi
    
    if [ -f "$config_file" ]; then
        source "$config_file" 2>/dev/null || {
            echo "Error: Failed to load config from $config_file" >&2
            return 1
        }
    fi
    
    [ -n "$MSL_STATE_FILE" ] || MSL_STATE_FILE="/tmp/msl_count"
    [ -n "$MSL_DELAY" ] || MSL_DELAY="0.3"
    
    if [ ${#MSL_ACTIONS[@]} -eq 0 ]; then
        echo "Error: No actions defined in MSL_ACTIONS" >&2
        return 2
    fi
    
    return 0
}

msl_apply_cli_args() {
    local delay_arg="$1"
    local state_file_arg="$2"
    
    if [ -n "$delay_arg" ]; then
        MSL_DELAY="$delay_arg"
    fi
    
    if [ -n "$state_file_arg" ]; then
        MSL_STATE_FILE="$state_file_arg"
    fi
    
    return 0
}

msl_validate_config() {
    if ! echo "$MSL_DELAY" | grep -qE '^[0-9]+(\.[0-9]+)?$'; then
        echo "Error: MSL_DELAY must be a number (got: $MSL_DELAY)" >&2
        return 1
    fi
    
    local state_dir=$(dirname "$MSL_STATE_FILE")
    if [ ! -w "$state_dir" ]; then
        echo "Error: State file directory not writable: $state_dir" >&2
        return 1
    fi
    
    if [ ${#MSL_ACTIONS[@]} -gt "$MSL_ACTION_LIMIT" ]; then
        echo "Warning: MSL_ACTIONS count (${#MSL_ACTIONS[@]}) exceeds recommended limit ($MSL_ACTION_LIMIT)" >&2
    fi
    
    return 0
}
