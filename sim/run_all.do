onbreak {resume}

set TESTS {test_book test_add_sub test_logic test_memory test_branch \
           test_cond test_pc test_reset test_integration}

if {[file exists work]} { vdel -lib work -all }
vlib work
vlog -sv +define+MODELSIM ../tb/tb_pkg.sv
vlog -sv ../rtl/datapath/building_blocks.sv ../rtl/datapath/alu.sv \
         ../rtl/datapath/extend.sv ../rtl/datapath/regfile.sv \
         ../rtl/datapath/datapath.sv \
         ../rtl/controller/decoder.sv ../rtl/controller/condlogic.sv \
         ../rtl/controller/controller.sv \
         ../rtl/arm.sv ../rtl/imem.sv ../rtl/dmem.sv ../rtl/top.sv
vlog -sv +define+MODELSIM ../tb/driver.sv ../tb/monitor.sv ../tb/reference_model.sv \
         ../tb/scoreboard.sv ../tb/coverage.sv ../tb/tb_top.sv
file mkdir results
file delete -force results/summary.txt

foreach t $TESTS {
  vsim -voptargs=+acc work.tb_top +TEST=$t
  run -all
  quit -sim
}

echo ""
echo "======================= TONG KET REGRESSION ======================="
set f [open results/summary.txt r]
echo [read $f]
close $f
