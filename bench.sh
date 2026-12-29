#!/bin/sh
# Median wall time of 7 runs of recursive fib(25), Hemara vs python3.
cd "$(dirname "$0")"
median() {
  for i in 1 2 3 4 5 6 7; do
    s=$(date +%s%N)
    "$@" > /dev/null
    e=$(date +%s%N)
    echo $(( (e - s) / 1000000 ))
  done | sort -n | sed -n 4p
}
python3 --version
./hemara --version
echo "hemara fib(25): $(./hemara examples/bench_fib.hem)"
echo "python3 fib(25):    $(python3 examples/bench_fib.py)"
echo "hemara median: $(median ./hemara examples/bench_fib.hem) ms"
echo "python3 median:    $(median python3 examples/bench_fib.py) ms"
