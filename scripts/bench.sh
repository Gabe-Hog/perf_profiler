#!/usr/bin/env bash

TOOL="${1:-}"
shift
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/util/args.sh"

if [[ -z "$TOOL" ]]; then
    print_usage
    exit 1
fi
case "$TOOL" in
metric)
    exec bash "$SCRIPT_DIR/run_metric_benchmark.sh" "$@"
    ;;

profile)
    exec bash "$SCRIPT_DIR/run_profile_benchmark.sh" "$@"
    ;;
--help | -h)
    print_usage
    ;;

clean)
    echo "<Remains to be implemented>"
    echo "Contact support and we'll send a cleaner"
    ;;
plot)
    exec bash "$SCRIPT_DIR/plot.sh" "$@"
    ;;
*)
    echo "Unkown tool: $TOOL. Use --help for options"
    exit 1
    ;;
esac
