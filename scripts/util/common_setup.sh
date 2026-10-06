#!/usr/bin/env bash

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

TEST_RESULTS="$PROJECT_ROOT/results"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

expand_command() {
    local template="$1"
    local file="$2"
    local threads="$3"

    local command="$template"

    local output=""

    if [[ "$command" == *"{output}"* ]]; then
        output="$TMP_DIR/$(basename "$file").p${threads}.out"
    fi

    command="${command//\{file\}/$file}"
    command="${command//\{threads\}/$threads}"
    command="${command//\{output\}/$output}"

    read -r -a CMD <<<"$command"
}

setup() {
    local out_dir="$1"
    if [[ ! -f "$FILE" ]]; then
        echo "Error: file does not exist: $FILE" >&2
        exit 1
    fi

    CSV_RESULTS="$out_dir/csv"
    mkdir -p "$CSV_RESULTS"

    expand_command \
        "$COMMAND_TEMPLATE" \
        "$FILE" \
        "$THREAD_COUNT"
}
