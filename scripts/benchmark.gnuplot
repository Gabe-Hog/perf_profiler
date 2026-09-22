set terminal pngcairo size 1000,650 enhanced font "Arial,12"

set datafile separator whitespace
set grid
set xtics
set key outside
set xlabel "Threads"

NFILES = words(FILES)

set output OUT . "/time.png"
set title "Execution Time vs Threads"
set ylabel "Time (ms)"
unset yrange

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):4 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

unset output

set output OUT . "/throughput.png"
set title "Compression Throughput vs Threads"
set ylabel "Throughput (MB/s)"
unset yrange

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):5 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

unset output

set output OUT . "/speedup.png"
set title "Speedup vs Threads"
set ylabel "Speedup (x)"
set yrange [0:*]

plot DATA using 2:2 \
    with lines dt 2 lw 2 lc rgb "#888888" \
    title "Ideal", \
    for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):6 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

unset yrange
unset output

set output OUT . "/efficiency.png"
set title "Parallel Efficiency vs Threads"
set ylabel "Efficiency (%)"
set yrange [0:105]

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):7 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

unset yrange
unset output

set output OUT . "/ipc.png"
set title "Instructions Per Cycle vs Threads"
set ylabel "IPC"
set yrange [0:*]

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):8 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

unset yrange
unset output

set output OUT . "/cycles_per_byte.png"
set title "CPU Cost vs Threads"
set ylabel "Cycles / Byte"
set yrange [0:*]

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):9 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

unset yrange
unset output
set output OUT . "/branch_summary.png"
set multiplot layout 2,2 title "Branch Performance Summary"

set xlabel "Threads"
set ylabel "Branches"
unset yrange

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):10 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

set xlabel "Threads"
set ylabel "Branch Misses"
unset yrange

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):11 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

set xlabel "Threads"
set ylabel "Branch Miss Rate (%)"
set yrange [0:100]

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):($12 * 100) \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

set xlabel "Threads"
set ylabel "IPC"
set yrange [0:*]

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):8 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

unset multiplot
unset yrange
unset output


set output OUT . "/cache_summary.png"
set multiplot layout 2,2 title "Cache Performance Summary"

set xlabel "Threads"
set ylabel "Cache References"
unset yrange

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):13 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

set xlabel "Threads"
set ylabel "Cache Misses"
unset yrange

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):14 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

set xlabel "Threads"
set ylabel "Cache Miss Rate (%)"
set yrange [0:100]

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):($15 * 100) \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

set xlabel "Threads"
set ylabel "Cycles / Byte"
set yrange [0:*]

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):9 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

unset multiplot
unset yrange
unset output

set output OUT . "/performance_summary.png"
set multiplot layout 2,2 title "Compression Performance Summary"

set xlabel "Threads"
set ylabel "Throughput (MB/s)"
unset yrange

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):5 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

set xlabel "Threads"
set ylabel "Speedup (x)"
set yrange [0:*]

plot DATA using 2:2 \
    with lines dt 2 lw 2 lc rgb "#888888" \
    title "Ideal", \
    for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):6 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

set xlabel "Threads"
set ylabel "Efficiency (%)"
set yrange [0:105]

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):7 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

set xlabel "Threads"
set ylabel "Cycles / Byte"
set yrange [0:*]

plot for [i=1:NFILES] DATA using \
    (strcol(1) eq word(FILES,i) ? $2 : NaN):9 \
    with linespoints pt 7 lw 2 lc i \
    title word(FILES,i)

unset multiplot
unset yrange
unset output
