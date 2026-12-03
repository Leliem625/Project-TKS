onbreak {resume}

set ALL_TESTS {test_book test_add_sub test_logic test_memory test_branch \
               test_cond test_pc test_reset test_integration}
if {$argc > 0} { set TESTS [list $1] } else { set TESTS $ALL_TESTS }

catch {quit -sim}
if {[file exists work]} { catch {vdel -lib work -all} }
if {![file exists work]} { vlib work }
vmap work work
file copy -force testbench/memfile.dat memfile.dat
vlog -sv testbench/tb_pkg.sv
vlog -sv project/datapath/building_blocks.sv project/datapath/alu.sv \
         project/datapath/extend.sv project/datapath/regfile.sv \
         project/datapath/datapath.sv \
         project/controller/decoder.sv project/controller/condlogic.sv \
         project/controller/controller.sv \
         project/arm.sv project/imem.sv project/dmem.sv project/top.sv
vlog -sv testbench/driver.sv testbench/monitor.sv testbench/reference_model.sv \
         testbench/scoreboard.sv testbench/coverage.sv testbench/tb_top.sv

file mkdir results
file mkdir results/waveforms
file delete -force results/summary.txt
if {[catch {batch_mode} bm]} { set bm 0 }

foreach t $TESTS {
  catch {quit -sim}
  vsim -suppress 7061 -voptargs=+acc -wlf results/waveforms/$t.wlf work.tb_top +TEST=$t +APPEND
  if {!$bm} { catch {do testbench/wave.do} } else { catch {log -r /*} }
  run -all
}
if {!$bm} { catch {wave zoom full} }

if {[file exists results/summary.txt]} {
  echo ""
  echo "======================= TONG KET ======================="
  set f [open results/summary.txt r]
  echo [read $f]
  close $f
}
echo "Waveform: results/waveforms/<test>.wlf   (xem lai: do testbench/view.do <test>)"
