onbreak {resume}

set ALL_TESTS {test_book test_add_sub test_logic test_memory test_branch \
               test_cond test_pc test_reset test_integration}
if {$argc > 0} { set TESTS [list $1] } else { set TESTS $ALL_TESTS }

catch {quit -sim}
if {[file exists work]} { catch {vdel -lib work -all} }
if {![file exists work]} { vlib work }
vmap work work
vlog -sv ../tb/tb_pkg.sv
vlog -sv ../rtl/datapath/building_blocks.sv ../rtl/datapath/alu.sv \
         ../rtl/datapath/extend.sv ../rtl/datapath/regfile.sv \
         ../rtl/datapath/datapath.sv \
         ../rtl/controller/decoder.sv ../rtl/controller/condlogic.sv \
         ../rtl/controller/controller.sv \
         ../rtl/arm.sv ../rtl/imem.sv ../rtl/dmem.sv ../rtl/top.sv
vlog -sv ../tb/driver.sv ../tb/monitor.sv ../tb/reference_model.sv \
         ../tb/scoreboard.sv ../tb/coverage.sv ../tb/tb_top.sv

file mkdir results
file mkdir results/waveforms
if {[llength $TESTS] > 1} { file delete -force results/summary.txt }
if {[catch {batch_mode} bm]} { set bm 0 }

foreach t $TESTS {
  catch {quit -sim}
  vsim -suppress 7061 -voptargs=+acc -wlf results/waveforms/$t.wlf work.tb_top +TEST=$t
  if {!$bm} { catch {do wave.do} } else { catch {log -r /*} }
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
echo "Waveform: results/waveforms/<test>.wlf   (xem lai: do view.do <test>)"
