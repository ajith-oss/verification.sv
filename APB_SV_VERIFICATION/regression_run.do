quit -sim
cd C:/CODING/APB_SV_VERIFICATION
if {![file exists work]} { vlib work }
vlog -sv +acc +cover=bcefst apb_top.sv

set ucdb_files {}
foreach t {WRITE_ONLY READ_ONLY WR_RD MIXED} {
    quit -sim
    echo "========================================"
    echo " Running Test: $t"
    echo "========================================"
    vsim -voptargs="+acc" -coverage -assertdebug -sv_seed random work.apb_tb_top +$t
    onfinish stop
    run -all
    coverage save "_tmp_${t}.ucdb"
    lappend ucdb_files "_tmp_${t}.ucdb"
}

quit -sim
set _tmp_merged "_tmp_merged_regression.ucdb"
set _tmp_rpt    "_tmp_regression_report.txt"
vcover merge $_tmp_merged {*}$ucdb_files
vcover report -details -cvg -assert -directive -codeAll -file $_tmp_rpt $_tmp_merged
source cov_summary.tcl
print_cov_summary $_tmp_rpt
catch { file delete -force {*}$ucdb_files $_tmp_merged $_tmp_rpt vcover.log vsim.wlf }
view transcript
