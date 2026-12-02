#!/usr/bin/env bash

set -euo pipefail

if [[ "$#" -ne 4 ]]; then
    echo "Usage: $0 <command-template> <file> <threads> <output-dir>" >&2
    exit 1
fi

COMMAND_TEMPLATE="$1"
FILE="$2"
THREAD_COUNT="$3"
OUTPUT_DIR="$4"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/util/common_setup.sh"

BASENAME="$(basename "$FILE")"

expand_command \
    "$COMMAND_TEMPLATE" \
    "$FILE" \
    "$THREAD_COUNT"

PERF_DATA="$OUTPUT_DIR/${BASENAME}.threads-${THREAD_COUNT}.perf.data"

PERF_REPORT_CG="$OUTPUT_DIR/${BASENAME}.threads-${THREAD_COUNT}.perf_cg.txt"
PERF_REPORT_FLAT="$OUTPUT_DIR/${BASENAME}.threads-${THREAD_COUNT}.perf_flat.txt"

/usr/bin/perf record \
    -F 999 \
    -o "$PERF_DATA" \
    -g \
    --call-graph dwarf \
    "${CMD[@]}" \
    >/dev/null

/usr/bin/perf report \
    --stdio \
    -g \
    -i "$PERF_DATA" \
    >"$PERF_REPORT_CG"

/usr/bin/perf report \
    --stdio \
    -q \
    --no-children \
    -i "$PERF_DATA" \
    >"$PERF_REPORT_FLAT"
