# Simple performance metric collector

Uses various tools perf, time and valgrind to collect perfromance metrics of C/C++ programs.

## Notice

Assumes the user has downloaded perf, time and valgrind as tools to collect metrics.

Assumes the user has added a program to benchmark e.g. pigz.

Assumes the program has been comipled with the -g flag.

To change executable change path of EXECUTABLE (in ./util/common_setup.sh) to the correct program. 

``` 
    EXECUTABLE=<"$PROJECT_ROOT/programs/pigz/pigz">
```

If benchmarking pigz run the following inside test_files to generate test files:

```
base64 /dev/urandom | head -c 10000000 > testfile_10MB

base64 /dev/urandom | head -c 100000000 > testfile_100MB

base64 /dev/urandom | head -c 1000000000 > testfile_1GB

base64 /dev/urandom | head -c 5000000000 > testfile_5GB
```

For some libraries e.g. libc-6 to get the function name instead of the compiled hexadecimal address (on Arch Linux) the following commands may need to be run:

```
sudo pacman -S debuginfod
```

confirm the existence with:

```
echo "$DEBUGINFOD_URLS"

expected: https://debuginfod.archlinux.org
```

tell perf to use it with either:

```
perf config buildid-cache.debuginfod=https://debuginfod.archlinux.org

or 

perf config record.debuginfod=https://debuginfod.archlinux.org

```

To start the analysis run the following from the project root. It will run by default 3 iterations for each file, each thread and for each analysis tool.

```
    make run
```

After completed analysis to generate graphs run the following:

```
    make plot
```
