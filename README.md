# Perfromance benchmarking tool

A simple Bash based performance metric and profiling tool for C/C++ programs.

The tool runs a program agianst one or more input files and measures the performance accross different thread counts. It supports two modes:

- Metric: collects normal execution time metrics and `perf stat` measurements.

- Record: collects profiling data using `perf record` or `Valgrind`.

The benchmarked program should be compiled with debug information (`-g`) when using profiling tools.

# Requirements

The following tools are required:

- bash
- make
- nproc
- time
- perf

valgrind — for Valgrind profiling

gnuplot — for plotting

The programs being benched must already be compiled and executable.

For profiling, compile the program with debug information

```
gcc -g -02 example_program.c -o program
```

or

```
g++ -g -02 example_program.cpp -o program
```

# Project Structure
```text
.
├── init.sh
├── Makefile
├── README.md
└── scripts/
    ├── bench.sh
    ├── run_metric_benchmark.sh
    ├── run_profile_benchmark.sh
    ├── time_benchmark.sh
    ├── perf_stat_benchmark.sh
    ├── perf_record_benchmark.sh
    ├── valgrind_benchmark.sh
    ├── aggreator.sh
    ├── plot.sh
    ├── benchmark.gnuplot
    └── util/
        ├── args.sh
        ├── common_setup.sh
        └── csv.sh
```

# Setup 

Install the bench command: 

```bash
./init.sh 
```
or 

```
make init
```

The program to benchmark is provided through `--command`. 

# Usage 

## Metric
Collect execution time and perf metrics: 

```
perf_profile  metric \
    --command './my_program --threads {threads} {file}' \
    --runs 3
```

## Profile with perf

```
perf-profile profile \
    --tool perf \
    --command './my_program --threads {threads} {file}' \
    --runs 1
```

## Profile with valgrind 

```
perf-profile profile \
    --tool valgrind \
    --command './my_program --threads {threads} {file}' \
    --runs 1
```

### Command placeholders

Command supports:

`{file}` - Input file being benchmarked.
`{threads}` - Current thread count.
`{output}`  - Output file (profiled programs output is discarded) 

`{file}` is required

For example:

```
--command './my_program --threads {threads} {file}'
```
### Options

```
--command <command>       Command to benchmark
--runs <number>           Number of runs
--max-threads <number>    Maximum number of threads
--tool <tool>             perf or valgrind
--output <directory>      Output directory
-h, --help                Show help
```

#### Maximum Threads

`--max-threads` controls the maximum number of threads.

Thread counts are generated as a power of two 

For example `--max-threads 16` runs with the following threads:

```
1  2  4  8  16
```
If `--max-threads` is not specified, it defaults to the number of processors reported by nproc.
If benchmarking pigz run the following inside test_files to generate test files:


#### Input Files

Input files can be supplied after the options:

```
perf-profile metric \
    --command './my_program --threads {threads} {file}' \
    --runs 3 \
    test_files/input.dat
```

Directories are also supported.

If no files are supplied, the default files configured in scripts/util/args.sh are used.

## Results

By default, results are stored under:

```
~/.local/share/bench/runs/
```

Each run gets a timestamped directory.

A custom output location can be specified with:

```
--output ./results
```
## Plotting

After running a benchmark, generate plots with:

```
perf-profile plot
```
By default, plots are generated from the most recent benchbmark results.

To generate plots from a specific result directory.

```
perf-profile plot <location>
```

For example:

```
perf-profile plot ./results/2026-10-06_14-30-00
```
The plots are generated in the specified results directory.

# Perf Debug information

On Arch linux systems, perf may need debug information to resolve symbols from system libraries.

```
sudo pacman -S debuginfod
```
then configure perf:

```
perf config buildid-cache.debuginfod=https://debuginfod.archlinux.org
```
