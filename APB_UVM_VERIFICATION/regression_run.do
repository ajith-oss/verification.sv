quit -sim
cd C:/CODING/APB_UVM_VERIFICATION
if {![file exists work]} { vlib work }
if {![file exists logs]} { file mkdir logs }
vlog -sv +acc +cover=bcefst apb_tb_top.sv

set tests {WRITE_ONLY READ_ONLY WR_RD MIXED}
set ucdb_files {}

foreach t $tests {
    quit -sim
    transcript file "logs/${t}.log"
    echo "========================================================================"
    echo " TEST CASE : $t"
    echo "========================================================================"
    vsim -voptargs="+acc" -coverage -assertdebug -sv_seed random work.apb_test_tb +$t
    onfinish stop
    run -all
    echo "========================================================================"
    echo " END OF TEST CASE : $t  (Log saved: logs/${t}.log)"
    echo "========================================================================"
    coverage save "_tmp_${t}.ucdb"
    lappend ucdb_files "_tmp_${t}.ucdb"
}

quit -sim
transcript file "logs/regression_summary.log"

# --- Print Per-Test Case Summary Table ---
puts ""
puts "+------------------------------------------------------------------------------------------------------------------+"
puts "|                                    PER-TEST CASE REGRESSION OUTPUT SUMMARY                                       |"
puts "+--------------+--------------+--------+--------------+------------+-----------+-----------+--------+----------------+"
puts [format "| %-12s | %-12s | %-6s | %-12s | %-10s | %-9s | %-9s | %-6s | %-14s |" \
    "Test Case" "Mode" "Writes" "Read Matched" "Mismatches" "UVM_ERROR" "UVM_FATAL" "Status" "Log File"]
puts "+--------------+--------------+--------+--------------+------------+-----------+-----------+--------+----------------+"

foreach t $tests {
    set lf "logs/${t}.log"
    set mode "-"
    set wr_cnt 0
    set rd_ok 0
    set rd_fail 0
    set uvm_err -1
    set uvm_fat -1

    if {[file exists $lf]} {
        set fh [open $lf r]
        set txt [read $fh]
        close $fh
        foreach raw_l [split $txt "\n"] {
            set l [string trimright $raw_l "\r"]
            if {[regexp {Mode selected:\s+(\S+)} $l -> m]} { set mode $m }
            if {[string match "*apb_write_operation*" $l]} { incr wr_cnt }
            if {[string match "*apb_read_operation_matched*" $l]} { incr rd_ok }
            if {[string match "*apb_read_opearation_not_matched*" $l]} { incr rd_fail }
            if {[regexp {UVM_ERROR\s*:\s*(\d+)} $l -> e]} { set uvm_err $e }
            if {[regexp {UVM_FATAL\s*:\s*(\d+)} $l -> f]} { set uvm_fat $f }
        }
    }

    set status [expr {($uvm_err == 0 && $uvm_fat == 0 && $rd_fail == 0 && ($wr_cnt + $rd_ok) > 0) ? "PASS" : "FAIL"}]
    puts [format "| %-12s | %-12s | %-6d | %-12d | %-10d | %-9s | %-9s | %-6s | %-14s |" \
        $t $mode $wr_cnt $rd_ok $rd_fail $uvm_err $uvm_fat $status "${t}.log"]
}
puts "+--------------+--------------+--------+--------------+------------+-----------+-----------+--------+----------------+"
puts "Separate test case logs saved in: C:/CODING/APB_UVM_VERIFICATION/logs/"
puts ""

# --- Merge Coverage Across All Tests ---
set _tmp_merged "_tmp_merged_regression.ucdb"
set _rpt        "regression_cov_report.txt"
vcover merge $_tmp_merged {*}$ucdb_files
vcover report -details -cvg -assert -directive -codeAll -file $_rpt $_tmp_merged
source cov_summary.tcl
print_cov_summary $_rpt
catch { file delete -force {*}$ucdb_files $_tmp_merged vcover.log vsim.wlf }
view transcript
