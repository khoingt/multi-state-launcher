#!/bin/bash

msl_load_config() {
    local config_file="${MSL_CONFIG:=$HOME/.config/msl/config}"

    # Default to a user-specific state file to avoid shared /tmp collisions
    MSL_STATE_FILE="${MSL_STATE_FILE:-/tmp/msl_${UID}_count}"
    MSL_DELAY="${MSL_DELAY:-0.3}"
    MSL_ACTION_LIMIT=10
    MSL_MAX_DELAY=10
    
    if [ -z "${MSL_ACTIONS+x}" ]; then
        declare -g -a MSL_ACTIONS=()
    fi
    
    if [ -f "$config_file" ]; then
        # Warn if config file is writable by others (potential tampering)
        if [ "$(stat -c '%a' "$config_file" 2>/dev/null)" ] && \
           [ "$(stat -c '%a' "$config_file" | cut -c3)" -ge 2 ]; then
            echo "Warning: Config file $config_file is world-writable. Consider: chmod 600 $config_file" >&2
        fi
        source "$config_file" 2>/dev/null || {
            echo "Error: Failed to load config from $config_file" >&2
            return 1
        }
    fi
    
    [ -n "$MSL_STATE_FILE" ] || MSL_STATE_FILE="/tmp/msl_${UID}_count"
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
    
    # Cap delay to prevent DoS via unreasonable sleep values
    if [ "$(echo "$MSL_DELAY > $MSL_MAX_DELAY" | bc 2>/dev/null)" = "1" ]; then
        echo "Error: MSL_DELAY ($MSL_DELAY) exceeds maximum ($MSL_MAX_DELAY seconds)" >&2
        return 1
    fi
    
    local state_dir=$(dirname "$MSL_STATE_FILE")
    if [ ! -w "$state_dir" ]; then
        echo "Error: State file directory not writable: $state_dir" >&2
        return 1
    fi
    
    # Validate state file path is under /tmp or XDG_RUNTIME_DIR
    local resolved_dir=$(cd "$state_dir" 2>/dev/null && pwd -P)
    case "$resolved_dir" in
        /tmp|/tmp/*|"${XDG_RUNTIME_DIR}"|"${XDG_RUNTIME_DIR}"/*)  ;;
        *)
            echo "Warning: MSL_STATE_FILE should be under /tmp or \$XDG_RUNTIME_DIR (got: $MSL_STATE_FILE)" >&2
            ;;
    esac
    
    if [ ${#MSL_ACTIONS[@]} -gt "$MSL_ACTION_LIMIT" ]; then
        echo "Warning: MSL_ACTIONS count (${#MSL_ACTIONS[@]}) exceeds recommended limit ($MSL_ACTION_LIMIT)" >&2
    fi
    
    return 0
}
