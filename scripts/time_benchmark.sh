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
TMP_DIR=$(mktemp -d)
OUTPUT="$TMP_DIR/${BASENAME}.p${THREAD_COUNT}.gz"
TMP="$TMP_DIR/tmp_time.txt"
trap 'rm -rf "$TMP_DIR"' EXIT

CSV_FILE="$CSV_RESULTS/sys.csv"
csv_init "$CSV_FILE" \
    "file,threads,elapsed_s,cpu,mem,input_io,output_io"

/usr/bin/time \
    -f "elapsed=%e cpu=%P rss=%M input=%I output=%O" \
    -o "$TMP" \
    "$EXECUTABLE" \
    -p "$THREAD_COUNT" \
    -c "$FILE"\
    > /dev/null #"$OUTPUT"
  

ELAPSED=$(grep -oP 'elapsed=\K[^ ]+' "$TMP")
CPU=$(grep -oP 'cpu=\K[^ ]+' "$TMP" | tr -d '%')
RSS=$(grep -oP 'rss=\K[^ ]+' "$TMP")
INPUT_IO=$(grep -oP 'input=\K[^ ]+' "$TMP")
OUTPUT_IO=$(grep -oP 'output=\K[^ ]+' "$TMP")

echo "$(basename "$FILE"),$THREAD_COUNT,$ELAPSED,$CPU,$RSS,$INPUT_IO,$OUTPUT_IO" \
    >> "$CSV_FILE"

