if {$argc > 0} { set T $1 } else { set T test_add_sub }
set W results/waveforms/$T.wlf
if {![file exists $W]} {
  echo "Chua co $W -> chay 'do run.do' truoc"
} else {
  catch {dataset close $T}
  dataset open $W $T
  set f [open testbench/wave.do r]
  set lines [split [read $f] "\n"]
  close $f
  foreach l $lines {
    if {[string trim $l] eq ""} continue
    regsub -all { /tb_top} $l " $T:/tb_top" l
    catch {eval $l}
  }
  wave zoom full
}
