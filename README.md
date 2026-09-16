# Simple performance metric collector

## Notice

Assumes the user has added a program to benchmark e.g. pigz.

To change executable change path of EXECUTABLE to the correct program.

``` 
    EXECUTABLE="$PROJECT_ROOT/programs/pigz/pigz"
```

If benchmarking pigz run the following inside test_files to generate test files:

```
base64 /dev/urandom | head -c 10000000 > testfile_10MB

base64 /dev/urandom | head -c 10000000 > testfile_100MB

base64 /dev/urandom | head -c 1000000000 > testfile_1GB

base64 /dev/urandom | head -c 5000000000 > testfile_5GB
```