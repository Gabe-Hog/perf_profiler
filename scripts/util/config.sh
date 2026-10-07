#!/usr/bin/env bash
#
# Default configuration values are provided in this file.
# BASE_DIR must be defined by the caller sourcing this file.
#

# Default benchmark input files.
DEFAULT_FILES=(
    "$BASE_DIR/test_files/testfile_10MB"
    "$BASE_DIR/test_files/testfile_100MB"
    "$BASE_DIR/test_files/testfile_1GB"
    "$BASE_DIR/test_files/testfile_5GB"
)

# Default directory where benchmark runs are stored.
DEFAULT_OUTPUT_DIR="$HOME/.local/share/bench/runs"
