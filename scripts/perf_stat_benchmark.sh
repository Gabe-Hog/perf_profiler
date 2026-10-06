#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 4 ]]; then
    echo "Usage: $0 <command-template> <file> <threads> <output-dir>" >&2
    exit 1
fi

COMMAND_TEMPLATE="$1"
FILE="$2"
THREAD_COUNT="$3"
RESULTS_DIR="$4"
if [[ "$COMMAND_TEMPLATE" != *"{file}"* ]]; then
    echo "Error: command template must contain {file}" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UTIL_DIR="$SCRIPT_DIR/util"

source "$UTIL_DIR/common_setup.sh"
source "$UTIL_DIR/csv.sh"

setup "$RESULTS_DIR"

BASENAME="$(basename "$FILE")"
INPUT_SIZE="$(stat -c% s "$FILE")"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

PERF_RESULT="$TMP/perf.txt"
CSV_FILE="$CSV_RESULTS/perf.csv"

PERF_EVENTS=(
    task-clock
    context-switches
    cpu-migrations
    page-faults
    cycles
    instructions
    branches
    branch-misses
    cache-references
    cache-misses
)

PERF_EVENT_LIST="$(
    IFS=,
    echo "${PERF_EVENTS[*]}"
)"

FILE_ESCAPED="$(printf '%q' "$FILE")"
THREADS_ESCAPED="$(printf '%q' "$THREAD_COUNT")"

csv_init "$CSV_FILE" \
    "file,threads,input_bytes,task_clock_ms,context_switches,cpu_migrations,page_faults,cycles,instructions,branches,branch-misses,cache-references,cache-misses"

CMD="$COMMAND_TEMPLATE"
CMD="${CMD//\{file\}/$FILE_ESCAPED}"
CMD="${CMD//\{threads\}/$THREADS_ESCAPED}"

perf stat \
    -x ',' \
    -o "$PERF_RESULT" \
    -e "$PERF_EVENT_LIST" \
    bash -c "$CMD" \
    >/dev/null

PERF_VALUES=$(awk -F',' '
    {
        values[$3] = $1
    }
    END {
        print values["task-clock:u"] "," \
              values["context-switches:u"] "," \
              values["cpu-migrations:u"] "," \
              values["page-faults:u"] "," \
              values["cpu_core/cycles/u"] "," \
              values["cpu_core/instructions/u"] "," \
              values["cpu_core/branches/u"] "," \
              values["cpu_core/branch-misses/u"] "," \
              values["cpu_core/cache-references/u"] "," \
              values["cpu_core/cache-misses/u"]
    }
' "$PERF_RESULT")

csv_append "$CSV_FILE" \
    "$BASENAME" \
    "$THREAD_COUNT" \
    "$INPUT_SIZE" \
    $PERF_VALUES
