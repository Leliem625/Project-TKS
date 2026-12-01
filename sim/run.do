onbreak {resume}

if {$argc > 0} { set TEST $1 } else { set TEST test_add_sub }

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

vsim -voptargs=+acc work.tb_top +TEST=$TEST
if {![batch_mode]} { do wave.do }
run -all
