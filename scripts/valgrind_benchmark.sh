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

VALGRIND_DATA="$TEST_RESULTS/valgrid_record/"
mkdir -p $VALGRIND_DATA
valgrind_out="$VALGRIND_DATA/${BASENAME}.p${THREAD_COUNT}.out"

valgrind --tool=callgrind --callgrind-out-file="$valgrind_out" "$EXECUTABLE" -p "$THREAD_COUNT" -c "$FILE" 2> /dev/null > /dev/null
annotation_report="$VALGRIND_DATA/${BASENAME}.p${THREAD_COUNT}.txt"

callgrind_annotate --auto=yes "$valgrind_out" > "$annotation_report"
