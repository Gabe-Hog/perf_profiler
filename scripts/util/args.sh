#!/usr/bin/env bash

DEFAULT_FILES=(
    "$BASE_DIR/test_files/testfile_10MB"
    "$BASE_DIR/test_files/testfile_100MB"
    "$BASE_DIR/test_files/testfile_1GB"
    "$BASE_DIR/test_files/testfile_5GB"
)

DEFAULT_OUTPUT_DIR="$HOME/.local/share/bench/runs"

print_usage() {
    cat <<EOF
Usage:
    $0 --command <command> --runs <number> [options] [files...]

Required:
    --command <command>       Command template to benchmark
    --runs <number>           Number of runs per configuration

Optional:
    --max-threads <number>    Maximum number of threads (default: $(nproc))
    --tool <tool>             Recording tool: perf or valgrind
    --output <directory>      Output directory
                              (default: $DEFAULT_OUTPUT_DIR)
    --                        Stop parsing options; remaining arguments are files
    help                Show this help

Command placeholders:
    {file}                    Input file
    {threads}                 Current thread count

If no files are supplied, the default test files are used.

Examples:

    Metric:

    $0 \\
        --command 'pigz -p {threads} -c {file}' \\
        --runs 5

    Record with perf:

    $0 \\
        --tool perf \\
        --command 'pigz -p {threads} -c {file}' \\
        --max-threads 16 \\
        --runs 1

    Record with valgrind:

    $0 \\
        --tool valgrind \\
        --command 'pigz -p {threads} -c {file}' \\
        --max-threads 4 \\
        --runs 1
    
    clean

    help
EOF
}

parse_args() {
    TOOL=""
    COMMAND_TEMPLATE=""
    RUNS=""
    MAX_THREADS="$(nproc)"
    FILES=()
    OUTPUT_DIR="$DEFAULT_OUTPUT_DIR"

    while [[ $# -gt 0 ]]; do
        case "$1" in
        --command)
            if [[ $# -lt 2 ]]; then
                echo "Error: --command requires an argument." >&2
                exit 1
            fi

            COMMAND_TEMPLATE="$2"
            shift 2
            ;;

        --runs)
            if [[ $# -lt 2 ]]; then
                echo "Error: --runs requires an argument." >&2
                exit 1
            fi

            RUNS="$2"
            shift 2
            ;;

        --max-threads)
            if [[ $# -lt 2 ]]; then
                echo "Error: --max-threads requires an argument." >&2
                exit 1
            fi

            MAX_THREADS="$2"
            shift 2
            ;;

        --output)
            if [[ $# -lt 2 ]]; then
                echo "Error: --output requires an argument." >&2
                exit 1
            fi

            OUTPUT_DIR="$2"
            shift 2
            ;;

        --tool)
            if [[ $# -lt 2 ]]; then
                echo "Error: --tool requires an argument." >&2
                exit 1
            fi

            TOOL="$2"
            shift 2
            ;;

        -h | --help)
            print_usage
            exit 0
            ;;

        --)
            shift
            FILES+=("$@")
            break
            ;;

        -*)
            echo "Error: unknown option: $1" >&2
            print_usage >&2
            exit 1
            ;;

        *)
            FILES+=("$1")
            shift
            ;;
        esac
    done

    # Create a unique directory for this benchmark run.
    TIMESTAMP="$(date '+%Y-%m-%d_%H-%M-%S')"
    OUTPUT_DIR="$OUTPUT_DIR/$TIMESTAMP"

    mkdir -p "$OUTPUT_DIR"

    resolve_files
}

resolve_files() {
    # No files supplied -> use defaults.
    if ((${#FILES[@]} == 0)); then
        FILES=("${DEFAULT_FILES[@]}")
        return
    fi

    local resolved_files=()

    for path in "${FILES[@]}"; do
        if [[ -f "$path" ]]; then
            resolved_files+=("$path")

        elif [[ -d "$path" ]]; then
            while IFS= read -r -d '' file; do
                resolved_files+=("$file")
            done < <(find "$path" -type f -print0)

        else
            echo "Warning: '$path' does not exist, skipping." >&2
        fi
    done

    FILES=("${resolved_files[@]}")
}

validate_args() {
    if [[ -z "$COMMAND_TEMPLATE" ]]; then
        echo "Error: --command is required." >&2
        echo >&2
        print_usage >&2
        exit 1
    fi

    if [[ -z "$RUNS" ]]; then
        echo "Error: --runs is required." >&2
        echo >&2
        print_usage >&2
        exit 1
    fi

    if ! [[ "$RUNS" =~ ^[0-9]+$ ]] || ((RUNS < 1)); then
        echo "Error: --runs must be a positive integer." >&2
        exit 1
    fi

    if ! [[ "$MAX_THREADS" =~ ^[0-9]+$ ]] || ((MAX_THREADS < 1)); then
        echo "Error: --max-threads must be a positive integer." >&2
        exit 1
    fi

    if [[ "$COMMAND_TEMPLATE" != *"{file}"* ]]; then
        echo "Error: --command must contain the {file} placeholder." >&2
        exit 1
    fi

    if [[ -n "$TOOL" ]]; then
        case "$TOOL" in
        perf | valgrind)
            ;;
        *)
            echo "Error: unsupported tool: $TOOL" >&2
            echo "Supported tools: perf, valgrind" >&2
            exit 1
            ;;
        esac
    fi

    if ((${#FILES[@]} == 0)); then
        echo "Error: no valid files to benchmark." >&2
        exit 1
    fi
}
