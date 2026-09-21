#!/usr/bin/env bash

set -euo pipefail

PIGZ="../../pigz"

FILES=(
"../test_files/testfile_10MB"
"../test_files/testfile_100MB"
"../test_files/testfile_1GB"
"../test_files/testfile_5GB"
)

THREADS=(1 2 4 8 16)

RESULTS="../results/results_ElapsedTime_CPU_RSS.txt"

for FILE in "${FILES[@]}"; do
for THREAD_COUNT in "${THREADS[@]}"; do

    echo "Running $(basename "$FILE") with ${THREAD_COUNT} threads..."

    TMP=$(mktemp)

    /usr/bin/time \
        -f "elapsed=%e cpu=%P rss=%M" \
        -o "$TMP" \
        "$PIGZ" \
        -k \
        -p "$THREAD_COUNT" \
        "$FILE" \
        >/dev/null

    ELAPSED=$(grep -oP 'elapsed=\K[^ ]+' "$TMP")
    CPU=$(grep -oP 'cpu=\K[^ ]+' "$TMP" | tr -d '%')
    RSS=$(grep -oP 'rss=\K[^ ]+' "$TMP")

    echo "$(basename "$FILE"),$THREAD_COUNT,$ELAPSED,$CPU,$RSS" \
        >> "$RESULTS"

    rm -f "$TMP"
    rm -f "${FILE}.gz"

done
done
