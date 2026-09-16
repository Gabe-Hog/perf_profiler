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
source "$UTIL_DIR/csv.sh"

setup

BASENAME="$(basename "$FILE")"
INPUT_SIZE="$(stat -c%s "$FILE")"

OUTPUT="$TEST_RESULTS/${BASENAME}.p${THREAD_COUNT}.gz"
PERF_RESULT="$TEST_RESULTS/${BASENAME}.p${THREAD_COUNT}.perf.txt"
CSV_FILE="$CSV_RESULTS/perf.csv"

PERF_EVENTS=(
    task-clock
    context-switches
    cpu-migrations
    page-faults
    cache-references
    cache-misses
)

PERF_EVENT_LIST="$(IFS=,; echo "${PERF_EVENTS[*]}")"

perf stat \
    -x ',' \
    -o "$PERF_RESULT" \
    -e "$PERF_EVENT_LIST" \
    "$EXECUTABLE" \
    -p "$THREAD_COUNT" \
    -c "$FILE" \
    > "$OUTPUT"

COMPRESSED_SIZE="$(stat -c%s "$OUTPUT")"

PERF_VALUES=$(awk -F',' '
    {
        values[$3] = $1
    }
    END {
        print values["task-clock:u"] "," \
              values["context-switches:u"] "," \
              values["cpu-migrations:u"] "," \
              values["page-faults:u"] "," \
              values["cpu_core/cache-references/u"] "," \
              values["cpu_core/cache-misses/u"]
    }
' "$PERF_RESULT")

csv_init "$CSV_FILE" \
    "file,threads,input_bytes,compressed_bytes,task_clock_ms,context_switches,cpu_migrations,page_faults,cache_references,cache_misses"

csv_append "$CSV_FILE" \
    "$BASENAME" \
    "$THREAD_COUNT" \
    "$INPUT_SIZE" \
    "$COMPRESSED_SIZE" \
    $PERF_VALUES
