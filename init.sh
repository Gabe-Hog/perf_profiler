#!/usr/bin/env bash

ENV_FILE="$HOME/.bashrc"
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BENCH_LAUNCHER="$PROJECT_DIR/scripts/bench.sh"

printf '\n%s\n' '# Performance benching tool' >>"$ENV_FILE"
printf "alias perf-profile='%s'\n" "bash $BENCH_LAUNCHER" >>"$ENV_FILE"

source "$ENV_FILE"

printf '%s\n' 'Performance benchmark tool successfully added'
