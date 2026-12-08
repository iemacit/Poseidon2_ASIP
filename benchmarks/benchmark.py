import time
import statistics
import sys
from pathlib import Path

PYTHON_DIR = Path(__file__).resolve().parent.parent / 'python'
sys.path.insert(0, str(PYTHON_DIR))

from constants import RC_EXT, RC_INT
from permutation import poseidon2_permutation

INPUT = [0, 1, 2]
RUNS = 1000
REPEATS = 5

def benchmark():
    for _ in range(10):
        poseidon2_permutation(INPUT, RC_EXT, RC_INT)

    measurements = []
    for _ in range(REPEATS):
        start = time.perf_counter_ns()
        for _ in range(RUNS):
            poseidon2_permutation(INPUT, RC_EXT, RC_INT)
        elapsed = time.perf_counter_ns() - start
        measurements.append(elapsed / RUNS)

    average_ns = statistics.mean(measurements)
    minimum_ns = min(measurements)
    print('POSEIDON2 PYTHON BENCHMARK')
    print('--------------------------')
    print(f'Iterations per repeat: {RUNS}')
    print(f'Repeats: {REPEATS}')
    print(f'Average: {average_ns / 1000:.2f} us')
    print(f'Minimum: {minimum_ns / 1000:.2f} us')
    print(f'Average throughput: {1_000_000_000 / average_ns:.2f} permutations/s')

if __name__ == '__main__':
    benchmark()
