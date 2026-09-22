#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

OUTPUT="$BASE_DIR/plots"
INPUT="$BASE_DIR/results/aggregated/aggregated.dat"

if [ ! -f "$INPUT" ]; then
    echo "Input data does not exist!"
    echo "do 'make run' first"
    exit 1
fi

mkdir -p "$OUTPUT"

FILES=$(tail -n +2 "$INPUT" | awk '{print $1}' | sort -u | tr '\n' ' ')

gnuplot -e "OUT='$OUTPUT'; DATA='$INPUT'; FILES='$FILES'" "$SCRIPT_DIR/benchmark.gnuplot"

echo "Succesfully generated plots"
echo "Find them under ./plots"
