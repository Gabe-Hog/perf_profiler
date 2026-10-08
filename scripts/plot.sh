#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

#Required by config.sh
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$SCRIPT_DIR/util/config.sh"

AGGREGATED_FILES=()

INPUT="${1:-}"
FILENAME="aggregated.dat"

if [[ -z "$INPUT" ]]; then
     if [[ ! -d "$DEFAULT_OUTPUT_DIR" ]]; then
        echo "Error: default output directory does not exist: $DEFAULT_OUTPUT_DIR" >&2
        exit 1
    fi
    RUN_DIR="$(
        find "$DEFAULT_OUTPUT_DIR" \
            -mindepth 1 \
            -maxdepth 1 \
            -type d \
            -printf '%T@ %p\n' |
            sort -nr |
            head -n1 |
            cut -d' ' -f2-
        )"
        if [[ ! -f "$RUN_DIR/$FILENAME" ]]; then
            echo "Error: no '$FILENAME' found in latest benchmark run: $RUN_DIR" >&2
            exit 1
        fi
        AGGREGATED_FILES=("$RUN_DIR/$FILENAME")

    elif [[ -f $INPUT ]]; then 
        if [[ "$(basename "$INPUT" )" != "$FILENAME" ]]; then
            echo "Error: expected and '$FILENAME' file." >&2
            exit 1
        fi

    AGGREGATED_FILES=("$INPUT")

    elif [[ -d "$INPUT" ]]; then
        mapfile -t AGGREGATED_FILES < <(
            find  "$INPUT" -type f -name "$FILENAME"
        )
    else 
        echo "Error '$INPUT' is not a file or directory " >&2
        exit 1
fi

if (( ${#AGGREGATED_FILES[@]} == 0 )); then
    echo "Error: no '$FILENAME' files found." >&2
    exit 1
fi


for aggregated in "${AGGREGATED_FILES[@]}"; do

    echo "Generating plots for $aggregated"

    RUN_DIR="$(cd "$(dirname "$aggregated")/.." && pwd)"
    PLOT_DIR="$RUN_DIR/plots"
    
    mkdir -p "$PLOT_DIR"
    

    FILES=$(awk 'NR > 1 {print $1}' "$aggregated" | sort -u | tr '\n' ' ')

    gnuplot -e "OUT='$PLOT_DIR'; DATA='$aggregated'; FILES='$FILES'" "$SCRIPT_DIR/benchmark.gnuplot"
    
    echo "Succesfully generated plots for $aggregated"
    echo "Find them at $PLOT_DIR"
done

