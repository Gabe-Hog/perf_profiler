#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$SCRIPT_DIR/util/config.sh"
source "$SCRIPT_DIR/util/args.sh"

VALGRIND_SCRIPT="$SCRIPT_DIR/valgrind_benchmark.sh"
PERF_RECORD_SCRIPT="$SCRIPT_DIR/perf_record_benchmark.sh"

parse_args "$@"
validate_args

case "$TOOL" in
perf)
    BENCHMARK_SCRIPT="$PERF_RECORD_SCRIPT"
    ;;

valgrind)
    BENCHMARK_SCRIPT="$VALGRIND_SCRIPT"
    ;;

*)
    echo "Error: unsupported record tool: $TOOL" >&2
    echo "Supported tools: perf, valgrind" >&2
    exit 1
    ;;
esac

THREADS=()

for ((thread = 1; thread <= MAX_THREADS; thread *= 2)); do
    THREADS+=("$thread")
done

for file in "${FILES[@]}"; do
    for thread in "${THREADS[@]}"; do
        for ((i = 1; i <= RUNS; i++)); do
            bash "$BENCHMARK_SCRIPT" \
                "$COMMAND_TEMPLATE" \
                "$file" \
                "$thread" \
                "$OUTPUT_DIR"
        done
    done
done

echo "Recording finished find the results at $OUTPUT_DIR"
