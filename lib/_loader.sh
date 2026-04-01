#!/bin/bash

msl_load_libs() {
    local lib_dir="$1"
    
    for lib in "$lib_dir"/[0-9][0-9]_*.sh; do
        if [ -f "$lib" ]; then
            source "$lib" || {
                echo "Error: Failed to load library: $lib" >&2
                return 1
            }
        fi
    done
    
    return 0
}
