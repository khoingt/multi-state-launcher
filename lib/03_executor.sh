#!/bin/bash

msl_executor_run() {
    local action_cmd="$1"
    
    if [ -z "$action_cmd" ]; then
        echo "Error: No command provided for execution" >&2
        return 2
    fi
    
    # Use bash -c instead of eval to execute in a subshell without
    # interpreting metacharacters in the parent shell context
    bash -c "$action_cmd" 2>/dev/null
    local exit_code=$?
    
    if [ $exit_code -ne 0 ]; then
        echo "Error: Command failed with exit code $exit_code: $action_cmd" >&2
        return $exit_code
    fi
    
    return 0
}

msl_executor_validate() {
    local action_cmd="$1"
    local first_word="${action_cmd%% *}"
    
    if ! command -v "$first_word" >/dev/null 2>&1; then
        echo "Error: Command not found or not executable: $first_word" >&2
        return 127
    fi
    
    return 0
}

msl_executor_run_safe() {
    local action_cmd="$1"
    
    msl_executor_validate "$action_cmd" || return $?
    msl_executor_run "$action_cmd" || return $?
    
    return 0
}
