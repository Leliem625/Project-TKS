#!/bin/sh
cd "$(dirname "$0")/.."
TESTS="test_book test_add_sub test_logic test_memory test_branch test_cond test_pc test_reset test_integration"
if [ "$1" = "all" ]; then RUN="$TESTS"; else RUN="${1:-test_add_sub}"; fi

mkdir -p results work
cp -f testbench/memfile.dat memfile.dat
iverilog -g2012 -o work/tb.vvp \
  testbench/tb_pkg.sv \
  project/datapath/building_blocks.sv project/datapath/alu.sv project/datapath/extend.sv \
  project/datapath/regfile.sv project/datapath/datapath.sv \
  project/controller/decoder.sv project/controller/condlogic.sv project/controller/controller.sv \
  project/arm.sv project/imem.sv project/dmem.sv project/top.sv \
  testbench/driver.sv testbench/monitor.sv testbench/reference_model.sv \
  testbench/scoreboard.sv testbench/coverage.sv testbench/tb_top.sv 2>&1 | grep -v "sorry: constant selects" || true
[ -f work/tb.vvp ] || exit 1

[ "$1" = "all" ] && rm -f results/summary.txt
for t in $RUN; do
  vvp -n work/tb.vvp +TEST=$t +APPEND $2 | grep -v "^WARNING\|readmemh: Unable to open memfile"
done
[ "$1" = "all" ] && echo "" && cat results/summary.txt
