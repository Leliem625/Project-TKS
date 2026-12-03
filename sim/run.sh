#!/bin/sh
cd "$(dirname "$0")"
TESTS="test_book test_add_sub test_logic test_memory test_branch test_cond test_pc test_reset test_integration"
if [ "$1" = "all" ]; then RUN="$TESTS"; else RUN="${1:-test_add_sub}"; fi

mkdir -p results work
iverilog -g2012 -o work/tb.vvp \
  ../tb/tb_pkg.sv \
  ../rtl/datapath/building_blocks.sv ../rtl/datapath/alu.sv ../rtl/datapath/extend.sv \
  ../rtl/datapath/regfile.sv ../rtl/datapath/datapath.sv \
  ../rtl/controller/decoder.sv ../rtl/controller/condlogic.sv ../rtl/controller/controller.sv \
  ../rtl/arm.sv ../rtl/imem.sv ../rtl/dmem.sv ../rtl/top.sv \
  ../tb/driver.sv ../tb/monitor.sv ../tb/reference_model.sv \
  ../tb/scoreboard.sv ../tb/coverage.sv ../tb/tb_top.sv 2>&1 | grep -v "sorry: constant selects" || true
[ -f work/tb.vvp ] || exit 1

[ "$1" = "all" ] && rm -f results/summary.txt
for t in $RUN; do
  vvp -n work/tb.vvp +TEST=$t +APPEND $2 | grep -v "^WARNING\|readmemh: Unable to open memfile"
done
[ "$1" = "all" ] && echo "" && cat results/summary.txt
