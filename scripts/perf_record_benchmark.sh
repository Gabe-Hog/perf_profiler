#!/usr/bin/env bash

set -euo pipefail

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <file> <threads>"
    exit 1
fi

FILE="$1"
THREAD_COUNT="$2"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
UTIL_DIR="$BASE_DIR/util"

source "$UTIL_DIR/common_setup.sh"

setup

BASENAME="$(basename "$FILE")"

OUTPUT="$TEST_RESULTS/${BASENAME}.p${THREAD_COUNT}.gz"
PERF_RECORD_DATA=$TEST_RESULTS/perf_record/
mkdir -p $PERF_RECORD_DATA
PERF_DATA="$PERF_RECORD_DATA/${BASENAME}.p${THREAD_COUNT}.perf.data"
PERF_REPORT="$PERF_RECORD_DATA/${BASENAME}.p${THREAD_COUNT}.perf.txt"

perf record \
    -o "$PERF_DATA" \
    -g \
    --call-graph dwarf \
    "$EXECUTABLE" \
    -p "$THREAD_COUNT" \
    -c "$FILE" \
    > "$OUTPUT"

perf report \
    --stdio \
    -i "$PERF_DATA" \
    > "$PERF_REPORT"