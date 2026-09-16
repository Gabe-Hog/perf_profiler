#!/usr/bin/env bash

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

EXECUTABLE="$PROJECT_ROOT/programs/pigz/pigz"
TEST_RESULTS="$PROJECT_ROOT/results"
CSV_RESULTS="$TEST_RESULTS/csv"

setup() {
    if [ ! -f "$FILE" ]; then
        echo "Error: file does not exist: $FILE"
        exit 1
    fi

    if [ ! -x "$EXECUTABLE" ]; then
        echo "Error: pigz executable not found: $EXECUTABLE"
        exit 1
    fi

    mkdir -p "$CSV_RESULTS"
}
