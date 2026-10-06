#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 4 ]]; then
    echo "Usage: $0 <command-template> <file> <threads> <output-dir>" >&2
    exit 1
fi

COMMAND_TEMPLATE="$1"
FILE="$2"
THREAD_COUNT="$3"
RESULT_DIR="$4"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UTIL_DIR="$SCRIPT_DIR/util"

source "$UTIL_DIR/common_setup.sh"
source "$UTIL_DIR/csv.sh"

setup "$RESULT_DIR"

BASENAME="$(basename "$FILE")"

TMP_DIR="$(mktemp -d)"
TMP="$TMP_DIR/time.txt"

trap 'rm -rf "$TMP_DIR"' EXIT

CSV_FILE="$CSV_RESULTS/sys.csv"

csv_init "$CSV_FILE" \
    "file,threads,elapsed_s,cpu,mem,input_io,output_io"

/usr/bin/time \
    -f "elapsed=%e cpu=%P rss=%M input=%I output=%O" \
    -o "$TMP" \
    "${CMD[@]}" \
    >/dev/null

ELAPSED=$(grep -oP 'elapsed=\K[^ ]+' "$TMP")
CPU=$(grep -oP 'cpu=\K[^ ]+' "$TMP" | tr -d '%')
RSS=$(grep -oP 'rss=\K[^ ]+' "$TMP")
INPUT_IO=$(grep -oP 'input=\K[^ ]+' "$TMP")
OUTPUT_IO=$(grep -oP 'output=\K[^ ]+' "$TMP")

csv_append "$CSV_FILE" \
    "$BASENAME" \
    "$THREAD_COUNT" \
    "$ELAPSED" \
    "$CPU" \
    "$RSS" \
    "$INPUT_IO" \
    "$OUTPUT_IO"
