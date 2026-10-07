#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$SCRIPT_DIR/util/config.sh"
source "$SCRIPT_DIR/util/args.sh"

SYS_BENCHMARK_SCRIPT="$SCRIPT_DIR/time_benchmark.sh"
PERF_BENCHMARK_SCRIPT="$SCRIPT_DIR/perf_stat_benchmark.sh"
AGGREGATE_RESULT_SCRIPT="$SCRIPT_DIR/aggreator.sh"

parse_args "$@"
validate_args

RESULT_CSV_DIR="$OUTPUT_DIR/csv"
SYS_RESULT="$RESULT_CSV_DIR/sys.csv"
PERF_RESULT="$RESULT_CSV_DIR/perf.csv"

THREADS=()

for ((thread = 1; thread <= MAX_THREADS; thread *= 2)); do
    THREADS+=("$thread")
done

for file in "${FILES[@]}"; do
    for thread in "${THREADS[@]}"; do
        for ((i = 1; i <= RUNS; i++)); do
            echo 'Running benchmark ... \n'
            echo "$COMMAND_TEMPLATE File: $file Threads: $thread"

            bash "$SYS_BENCHMARK_SCRIPT" \
                "$COMMAND_TEMPLATE" \
                "$file" \
                "$thread" \
                "$OUTPUT_DIR"

            bash "$PERF_BENCHMARK_SCRIPT" \
                "$COMMAND_TEMPLATE" \
                "$file" \
                "$thread" \
                "$OUTPUT_DIR"

        done
    done
done

echo "Benchmarks complete! Running aggregator..."

bash "$AGGREGATE_RESULT_SCRIPT" \
    "$PERF_RESULT" \
    "$SYS_RESULT" \
    "$OUTPUT_DIR"

echo "Aggregation of results complete."
echo "Find the results at $OUTPUT_DIR"
