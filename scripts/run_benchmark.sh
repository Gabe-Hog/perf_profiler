#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
THREADS=(1 2 4 8 16)
FILES=("testfile_10MB" "testfile_100MB" "testfile_1GB" "testfile_5GB")
RUNS="${1:-3}"

SYS_BENCHMARK_SCRIPT="$SCRIPT_DIR/time_benchmark.sh"
PERF_BENCHMARK_SCRIPT="$SCRIPT_DIR/perf_stat_benchmark.sh"
AGGREGATE_RESULT_SCRIPT="$SCRIPT_DIR/aggreator.sh"
RESULT_DIR="$BASE_DIR/results"
SYS_RESULT="$RESULT_DIR/csv/sys.csv"
PERF_RESULT="$RESULT_DIR/csv/perf.csv"

rm -f "$SYS_RESULT"
rm -f "$PERF_RESULT"

for file in "${FILES[@]}"; do 
    FULL_FILE_PATH="$BASE_DIR/test_files/$file"
    
    for thread in "${THREADS[@]}"; do
    
        for ((i=1; i<=RUNS; i++)); do   
            bash "$SYS_BENCHMARK_SCRIPT" "$FULL_FILE_PATH" "$thread"
            bash "$PERF_BENCHMARK_SCRIPT" "$FULL_FILE_PATH" "$thread"
        done
    done
done

echo "Benchmarks complete! Running aggregator..."
bash "$AGGREGATE_RESULT_SCRIPT" "$PERF_RESULT" "$SYS_RESULT"
echo "Aggregation of results complete"