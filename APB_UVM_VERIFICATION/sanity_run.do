quit -sim
cd C:/CODING/APB_UVM_VERIFICATION
if {![file exists work]} { vlib work }
vlog -sv +acc +cover=bcefst apb_tb_top.sv
vsim -voptargs="+acc" -coverage -assertdebug -sv_seed random work.apb_test_tb +MIXED
onfinish stop

set WildcardFilter ""
view wave
delete wave *
log /apb_test_tb/vif/*

add wave -divider "Clock & Reset"
add wave /apb_test_tb/vif/pclk
add wave /apb_test_tb/vif/presetn

add wave -divider "APB Control"
add wave /apb_test_tb/vif/pselx
add wave /apb_test_tb/vif/penable
add wave /apb_test_tb/vif/pwrite

add wave -divider "APB Address & Data"
add wave -radix unsigned /apb_test_tb/vif/paddr
add wave -radix hex      /apb_test_tb/vif/pwdata
add wave -radix hex      /apb_test_tb/vif/prdata

add wave -divider "Slave Response"
add wave /apb_test_tb/vif/pready
add wave /apb_test_tb/vif/pslave_error

run -all
set _tmp_ucdb "_tmp_sanity_cov.ucdb"
set _rpt      "sanity_cov_report.txt"
coverage save $_tmp_ucdb
vcover report -details -cvg -assert -directive -codeAll -file $_rpt $_tmp_ucdb
source cov_summary.tcl
print_cov_summary $_rpt
catch { file delete -force $_tmp_ucdb vcover.log }
