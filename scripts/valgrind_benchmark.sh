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

VALGRIND_OUT="$OUTPUT_DIR/${BASENAME}.threads-${THREAD_COUNT}.callgrind"
ANNOTATION_REPORT="$OUTPUT_DIR/${BASENAME}.threads-${THREAD_COUNT}.txt"

/usr/bin/valgrind \
    --tool=callgrind \
    --callgrind-out-file="$VALGRIND_OUT" \
    --collect-atstart=yes \
    --dump-instr=yes \
    --collect-jumps=yes \
    "${CMD[@]}" \
    >/dev/null

/usr/bin/callgrind_annotate \
    --tree=both \
    "$VALGRIND_OUT" \
    >"$ANNOTATION_REPORT"
