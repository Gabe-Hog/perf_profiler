#!/usr/bin/env bash

csv_init() {
    local file="$1"
    local header="$2"

    if [ ! -f "$file" ]; then
        echo "$header" > "$file"
    fi
}

csv_append() {
    local file="$1"
    shift

    printf '%s\n' "$(IFS=,; echo "$*")" >> "$file"
}
