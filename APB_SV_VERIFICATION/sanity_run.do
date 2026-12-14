quit -sim
cd C:/CODING/APB_SV_VERIFICATION
if {![file exists work]} { vlib work }
vlog -sv +acc +cover=bcefst apb_top.sv
vsim -voptargs="+acc" -coverage -assertdebug -sv_seed random work.apb_tb_top +MIXED


set WildcardFilter ""
view wave
delete wave *
log /apb_tb_top/vif/*

add wave -divider "Clock & Reset"
add wave /apb_tb_top/vif/pclk
add wave /apb_tb_top/vif/presetn

add wave -divider "APB Control"
add wave /apb_tb_top/vif/pselx
add wave /apb_tb_top/vif/penable
add wave /apb_tb_top/vif/pwrite

add wave -divider "APB Address & Data"
add wave -radix unsigned /apb_tb_top/vif/paddr
add wave -radix hex      /apb_tb_top/vif/pwdata
add wave -radix hex      /apb_tb_top/vif/prdata

add wave -divider "Slave Response"
add wave /apb_tb_top/vif/pready
add wave /apb_tb_top/vif/pslave_error

run -all
set _tmp_ucdb "_tmp_sanity_cov.ucdb"
set _tmp_rpt  "_tmp_sanity_report.txt"
coverage save $_tmp_ucdb
vcover report -details -cvg -assert -directive -codeAll -file $_tmp_rpt $_tmp_ucdb
source cov_summary.tcl
print_cov_summary $_tmp_rpt
catch { file delete -force $_tmp_ucdb $_tmp_rpt vcover.log }
