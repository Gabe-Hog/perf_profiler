#!/bin/bash

if [[ $# -ne 3 ]]; then
    echo "required args: <input1> <input2> <output-dir>"
    exit 1
fi

INPUT_METRICS="${1:-results.csv}"
INPUT_SYS="${2:-sys_info.csv}"
OUTPUT_DIR="$3"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
OUTPUT_DIR="$OUTPUT_DIR/aggregated"

mkdir -p "$OUTPUT_DIR"

awk -F ',' '
NR == FNR {
    if (FNR == 1) {
        for (i = 1; i <= NF; i++)
            col[$i] = i
        next
    }

    key = $col["file"] SUBSEP $col["threads"]

    count[key]++

    task_clock_time[key] += $col["task_clock_ms"]
    input_bytes[key] += $col["input_bytes"]

    cycles[key] += $col["cycles"]
    instructions[key] += $col["instructions"]

    branches[key] += $col["branches"]
    branch_misses[key] += $col["branch-misses"]

    cache_references[key] += $col["cache-references"]
    cache_misses[key] += $col["cache-misses"]

    next
}

{
    if (FNR == 1) {
        for (i = 1; i <= NF; i++)
            col2[$i] = i
        next
    }

    key = $col2["file"] SUBSEP $col2["threads"]

    count2[key]++  
    elapsed[key] += $col2["elapsed_s"]
    cpu[key] += $col2["cpu"]
    mem[key] += $col2["mem"]
    input_io[key] += $col2["input_io"]
    output_io[key] += $col2["output_io"]
}

END {
    print "file threads runs avg_time_ms throughput_MB_s speedup efficiency_percent ipc cycle_per_byte branches branch_misses branch_miss_ratio cache_references cache_misses cache_miss_ratio avg_cpu avg_mem avg_input avg_output"

    for (key in count) {
        n = count[key]
        
        if (count2[key] > 0)
            avg_time[key] = elapsed[key] / count2[key] * 1000
        else
            avg_time[key] = 0

        avg_input_bytes[key] = input_bytes[key] / n

        if (avg_time[key] > 0)
            avg_throughput[key] = avg_input_bytes[key] / (avg_time[key] / 1000) / 1000000
        else
            avg_throughput[key] = 0

        avg_ipc[key] = cycles[key] > 0 ? instructions[key] / cycles[key] : 0

        avg_cycle_byte[key] = input_bytes[key] > 0 ? cycles[key] / input_bytes[key] : 0

        avg_branches[key] = branches[key] / n
        avg_branch_misses[key] = branch_misses[key] / n

        avg_branch_miss_ratio[key] = branches[key] > 0 ? branch_misses[key] / branches[key] : 0

        avg_cache_references[key] = cache_references[key] / n
        avg_cache_misses[key] = cache_misses[key] / n

        avg_cache_miss_ratio[key] = cache_references[key] > 0 ? cache_misses[key] / cache_references[key] : 0

        if (count2[key] > 0) {
            avg_cpu[key] = cpu[key] / count2[key]
            avg_mem[key] = mem[key] / count2[key]
            avg_input_io_op[key] = input_io[key] / count2[key]
            avg_output_io_op[key] = output_io[key] / count2[key]
        } else {
            avg_cpu[key] = 0
            avg_mem[key] = 0
            avg_input_io_op[key] = 0
            avg_output_io_op[key] = 0
        }
    }

    for (key in count) {
        split(key, parts, SUBSEP)

        file = parts[1]
        threads = parts[2]

        baseline_key = file SUBSEP "1"

        if (baseline_key in avg_time && avg_time[baseline_key] > 0 && avg_time[key] > 0)
            speedup = avg_time[baseline_key] / avg_time[key]
        else
            speedup = 0

        efficiency = threads > 0 ? speedup / threads * 100 : 0

        printf "%s %s %d %.2f %.2f %.2f %.1f %.2f %.2f %.2f %.2f %.4f %.2f %.2f %.4f %.2f %.2f %.2f %.2f\n",
            file,
            threads,
            count[key],
            avg_time[key],
            avg_throughput[key],
            speedup,
            efficiency,
            avg_ipc[key],
            avg_cycle_byte[key],
            avg_branches[key],
            avg_branch_misses[key],
            avg_branch_miss_ratio[key],
            avg_cache_references[key],
            avg_cache_misses[key],
            avg_cache_miss_ratio[key],
            avg_cpu[key],
            avg_mem[key],
            avg_input_io_op[key],
            avg_output_io_op[key]
    }
}' "$INPUT_METRICS" "$INPUT_SYS" |
    {
        read -r header
        printf '%s\n' "$header"

        awk '
        {
            if ($1 ~ /10MB$/)
                key = 1
            else if ($1 ~ /100MB$/)
                key = 2
            else if ($1 ~ /1GB$/)
                key = 3
            else if ($1 ~ /5GB$/)
                key = 4
            else
                key = 99

            print key, $0
        }
    ' |
            sort -k1,1n -k3,3n |
            cut -d" " -f2-
    } >"$OUTPUT_DIR/aggregated.dat"
