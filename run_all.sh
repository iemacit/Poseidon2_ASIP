#!/usr/bin/env bash
# Reproduces the lint, simulation, mutation and unit synthesis results.
# Needs: python3, verilator 5, yosys, nextpnr-ecp5, g++.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build results
log=results/run_all.log
: > "$log"
{ python3 --version; verilator --version; yosys -V; nextpnr-ecp5 --version 2>&1; } | tee -a "$log"
RTL=$(ls rtl/*.v)
verilator --lint-only -Wall -Irtl --top-module poseidon2_rv64_decoder $RTL
echo "lint: 0 warnings" | tee -a "$log"
sim() { # top, sources...
  local top=$1; shift
  verilator --binary --timing -Wno-fatal -O3 -j 4 -Irtl --top-module "$top" --Mdir "build/$top" "$@" > "build/$top.build.log" 2>&1
  "build/$top/V$top" > "results/$top.log"
}
python3 verif/gen_unit_vectors.py
sim tb_units verif/tb_units.v rtl/field_add.v rtl/field_sub.v rtl/field_mul_montgomery_fast.v
grep -E 'vectors=|bins|^PASS|^FAIL' results/tb_units.log | tee -a "$log"
grep -q '^PASS' results/tb_units.log
for tb in tb_poseidon2_sponge tb_poseidon2_rv64_decoder_random tb_poseidon2_rv64_compiler_codes; do
  sim "$tb" "rtl/testbench/$tb.v" $RTL
  { echo "$tb"; grep -E '^(Total tests|Passed|Failed)' "results/$tb.log"; } | tee -a "$log"
  grep -qE '^Failed *: *0$' "results/$tb.log"
done
for n in 1 2; do
  sed "s/i < TOTAL_TESTS;/i < 100;/; s/Total tests: %0d\", TOTAL_TESTS/Total tests: %0d\", 100/" rtl/testbench/tb_field_mul_montgomery_fast_random.v > build/tb_mutant.v
  sim tb_field_mul_montgomery_fast_random build/tb_mutant.v "rtl/mutants/field_mul_montgomery_fast_mutant$n.v"
  f=$(grep -E '^Failed' results/tb_field_mul_montgomery_fast_random.log)
  echo "mutant$n $f" | tee -a "$log"
  [[ "$f" != "Failed: 0" ]]
done
python3 synth/run_synth.py | tee -a "$log"
echo "ALL DONE" | tee -a "$log"
