# ==============================================================================
# File        : cov_summary.tcl
# Description : Parses QuestaSim vcover report (-details -cvg -assert -directive -codeAll)
#               and prints a single unified Code + Functional + Assertion + Cover table
#               to the QuestaSim Transcript (Tcl 8.5+ compatible).
# ==============================================================================

proc print_cov_summary {report_file} {
    if {![file exists $report_file]} {
        puts "ERROR: Coverage report file '$report_file' not found."
        return
    }

    set fh [open $report_file r]
    set content [read $fh]
    close $fh
    set lines [split $content "\n"]

    set files_order {}
    array set code_data {}
    set cur_file ""
    set section "CODE"

    set cvg_order {}
    array set cvg_data {}
    set cur_cvg_item ""
    set cvg_total_pct "N/A"
    set cvg_types "0"
    set in_cvg_type 0

    set ast_order {}
    array set ast_data {}
    set pending_ast ""

    set dir_order {}
    array set dir_data {}
    set pending_dir ""
    set pending_dir_loc ""
    set dir_total_pct "N/A"
    set dir_total_cnt "0"

    set total_code_pct "N/A"

    foreach raw_line $lines {
        set line [string trimright $raw_line "\r"]

        if {[string match "COVERGROUP COVERAGE:*" $line]} {
            set section "CVG"
            continue
        }
        if {[string match "ASSERTION RESULTS:*" $line]} {
            set section "ASSERT"
            continue
        }
        if {[string match "DIRECTIVE COVERAGE:*" $line]} {
            set section "DIR"
            continue
        }
        if {[regexp {^Total Coverage By File.*:\s+([\d.]+)%} $line -> pct]} {
            set total_code_pct "${pct}%"
            set section "DONE"
            continue
        }

        if {$section eq "CODE"} {
            if {[regexp {^=== File:\s+(.+?)\s*$} $line -> fname]} {
                set cur_file $fname
                lappend files_order $cur_file
                set code_data($cur_file,stmt)   "-"
                set code_data($cur_file,branch) "-"
                set code_data($cur_file,cond)   "-"
                set code_data($cur_file,expr)   "-"
                set code_data($cur_file,fsm)    "-"
                set code_data($cur_file,toggle) "-"
                continue
            }
            if {$cur_file ne ""} {
                if {[regexp {^\s*Stmts\s+(\d+)\s+(\d+)\s+\d+\s+([\d.]+)} $line -> act hit pct]} {
                    set code_data($cur_file,stmt) [expr {$act > 0 ? "${pct}% (${hit}/${act})" : "-"}]
                    set code_data($cur_file,stmt_act) $act
                    set code_data($cur_file,stmt_hit) $hit
                } elseif {[regexp {^\s*Branches\s+(\d+)\s+(\d+)\s+\d+\s+([\d.]+)} $line -> act hit pct]} {
                    set code_data($cur_file,branch) [expr {$act > 0 ? "${pct}% (${hit}/${act})" : "-"}]
                    set code_data($cur_file,branch_act) $act
                    set code_data($cur_file,branch_hit) $hit
                } elseif {[regexp {^\s*FEC Condition Terms\s+(\d+)\s+(\d+)\s+\d+\s+([\d.]+)} $line -> act hit pct]} {
                    set code_data($cur_file,cond) [expr {$act > 0 ? "${pct}% (${hit}/${act})" : "-"}]
                    set code_data($cur_file,cond_act) $act
                    set code_data($cur_file,cond_hit) $hit
                } elseif {[regexp {^\s*FEC Expression Terms\s+(\d+)\s+(\d+)\s+\d+\s+([\d.]+)} $line -> act hit pct]} {
                    set code_data($cur_file,expr) [expr {$act > 0 ? "${pct}% (${hit}/${act})" : "-"}]
                    set code_data($cur_file,expr_act) $act
                    set code_data($cur_file,expr_hit) $hit
                } elseif {[regexp {^\s*States\s+(\d+)\s+(\d+)\s+\d+\s+([\d.]+)} $line -> act hit pct]} {
                    set code_data($cur_file,fsm_st_act) $act
                    set code_data($cur_file,fsm_st_hit) $hit
                } elseif {[regexp {^\s*Transitions\s+(\d+)\s+(\d+)\s+\d+\s+([\d.]+)} $line -> act hit pct]} {
                    set st_act 0
                    set st_hit 0
                    if {[info exists code_data($cur_file,fsm_st_act)]} {
                        set st_act $code_data($cur_file,fsm_st_act)
                        set st_hit $code_data($cur_file,fsm_st_hit)
                    }
                    set f_act [expr {$st_act + $act}]
                    set f_hit [expr {$st_hit + $hit}]
                    if {$f_act > 0} {
                        set f_pct [format "%.1f" [expr {100.0 * $f_hit / $f_act}]]
                        set code_data($cur_file,fsm) "${f_pct}% (${f_hit}/${f_act})"
                    } else {
                        set code_data($cur_file,fsm) "-"
                    }
                    set code_data($cur_file,fsm_act) $f_act
                    set code_data($cur_file,fsm_hit) $f_hit
                } elseif {[regexp {^\s*Toggle Bins\s+(\d+)\s+(\d+)\s+\d+\s+([\d.]+)} $line -> act hit pct]} {
                    set code_data($cur_file,toggle) [expr {$act > 0 ? "${pct}% (${hit}/${act})" : "-"}]
                    set code_data($cur_file,toggle_act) $act
                    set code_data($cur_file,toggle_hit) $hit
                }
            }
        } elseif {$section eq "CVG"} {
            if {[regexp {^TOTAL COVERGROUP COVERAGE:\s+([\d.]+)%\s+COVERGROUP TYPES:\s+(\d+)} $line -> pct types]} {
                set cvg_total_pct "${pct}%"
                set cvg_types $types
                set in_cvg_type 0
                continue
            }
            if {[regexp {^\s*CLASS\s+} $line] || [regexp {^\s*Covergroup instance\s+} $line]} {
                set in_cvg_type 0
                set cur_cvg_item ""
                continue
            }
            if {[regexp {^\s*TYPE\s+(\S+)\s+([\d.]+)%\s+\d+\s+(\S+)} $line -> name pct status]} {
                set in_cvg_type 1
                set cur_cvg_item $name
                lappend cvg_order $cur_cvg_item
                set cvg_data($cur_cvg_item,kind)   "Covergroup"
                set cvg_data($cur_cvg_item,pct)    "${pct}%"
                set cvg_data($cur_cvg_item,status) $status
                set cvg_data($cur_cvg_item,bins)   "-"
                continue
            }
            if {$in_cvg_type && [regexp {^\s*(Coverpoint|Cross)\s+(\S+)\s+([\d.]+)%\s+\d+\s+(\S+)} $line -> kind name pct status]} {
                set cur_cvg_item $name
                lappend cvg_order $cur_cvg_item
                set cvg_data($cur_cvg_item,kind)   $kind
                set cvg_data($cur_cvg_item,pct)    "${pct}%"
                set cvg_data($cur_cvg_item,status) $status
                set cvg_data($cur_cvg_item,bins)   "-"
                continue
            }
            if {$in_cvg_type && $cur_cvg_item ne "" && [regexp {^\s*covered/total bins:\s+(\d+)\s+(\d+)} $line -> hit tot]} {
                set cvg_data($cur_cvg_item,bins) "${hit}/${tot}"
                continue
            }
        } elseif {$section eq "ASSERT"} {
            if {[regexp {^\s*(/\S+)\s+(\S+\(\d+\))\s+(\d+)\s+(\d+)\s*$} $line -> aname loc fails passes]} {
                lappend ast_order $aname
                set ast_data($aname,loc)  $loc
                set ast_data($aname,fail) $fails
                set ast_data($aname,pass) $passes
                set pending_ast ""
                continue
            }
            if {[regexp {^\s*(/\S+)\s*$} $line -> aname]} {
                set pending_ast $aname
                continue
            }
            if {$pending_ast ne "" && [regexp {^\s+(\S+\(\d+\))\s+(\d+)\s+(\d+)\s*$} $line -> loc fails passes]} {
                lappend ast_order $pending_ast
                set ast_data($pending_ast,loc)  $loc
                set ast_data($pending_ast,fail) $fails
                set ast_data($pending_ast,pass) $passes
                set pending_ast ""
                continue
            }
        } elseif {$section eq "DIR"} {
            if {[regexp {^TOTAL DIRECTIVE COVERAGE:\s+([\d.]+)%\s+COVERS:\s+(\d+)} $line -> pct cnt]} {
                set dir_total_pct "${pct}%"
                set dir_total_cnt $cnt
                continue
            }
            if {[regexp {^\s*(/\S+)\s+\S+\s+\S+\s+\S+\s+(\S+\(\d+\))\s+(\d+)\s+(\S+)\s*$} $line -> dname loc hits status]} {
                lappend dir_order $dname
                set dir_data($dname,loc)    $loc
                set dir_data($dname,hits)   $hits
                set dir_data($dname,status) $status
                set pending_dir ""
                set pending_dir_loc ""
                continue
            }
            if {[regexp {^\s*(/\S+)\s+\S+\s+\S+\s+\S+\s+(\S+\(\d+\))\s*$} $line -> dname loc]} {
                set pending_dir $dname
                set pending_dir_loc $loc
                continue
            }
            if {$pending_dir ne "" && [regexp {^\s+(\d+)\s+(\S+)\s*$} $line -> hits status]} {
                lappend dir_order $pending_dir
                set dir_data($pending_dir,loc)    $pending_dir_loc
                set dir_data($pending_dir,hits)   $hits
                set dir_data($pending_dir,status) $status
                set pending_dir ""
                set pending_dir_loc ""
                continue
            }
        }
    }

    set sep "+--------------------------------------------------------------------------------------------------------------+"
    puts ""
    puts $sep
    puts [format "| %-108s |" "                              UNIFIED UVM VERIFICATION COVERAGE SUMMARY"]
    puts $sep

    # --- Code Coverage Table ---
    puts [format "| %-108s |" "1. CODE COVERAGE (by file)"]
    puts "+--------------------+---------------+---------------+---------------+---------------+----------+------------------+"
    puts [format "| %-18s | %-13s | %-13s | %-13s | %-13s | %-8s | %-16s |" \
        "File" "Statement" "Branch" "Condition" "Expression" "FSM" "Toggle"]
    puts "+--------------------+---------------+---------------+---------------+---------------+----------+------------------+"

    set tot_s_act 0; set tot_s_hit 0
    set tot_b_act 0; set tot_b_hit 0
    set tot_c_act 0; set tot_c_hit 0
    set tot_e_act 0; set tot_e_hit 0
    set tot_f_act 0; set tot_f_hit 0
    set tot_t_act 0; set tot_t_hit 0

    foreach f $files_order {
        puts [format "| %-18s | %-13s | %-13s | %-13s | %-13s | %-8s | %-16s |" \
            [string range $f 0 17] \
            $code_data($f,stmt) \
            $code_data($f,branch) \
            $code_data($f,cond) \
            $code_data($f,expr) \
            $code_data($f,fsm) \
            $code_data($f,toggle)]
        if {[info exists code_data($f,stmt_act)]}   { incr tot_s_act $code_data($f,stmt_act);   incr tot_s_hit $code_data($f,stmt_hit) }
        if {[info exists code_data($f,branch_act)]} { incr tot_b_act $code_data($f,branch_act); incr tot_b_hit $code_data($f,branch_hit) }
        if {[info exists code_data($f,cond_act)]}   { incr tot_c_act $code_data($f,cond_act);   incr tot_c_hit $code_data($f,cond_hit) }
        if {[info exists code_data($f,expr_act)]}   { incr tot_e_act $code_data($f,expr_act);   incr tot_e_hit $code_data($f,expr_hit) }
        if {[info exists code_data($f,fsm_act)]}    { incr tot_f_act $code_data($f,fsm_act);    incr tot_f_hit $code_data($f,fsm_hit) }
        if {[info exists code_data($f,toggle_act)]} { incr tot_t_act $code_data($f,toggle_act); incr tot_t_hit $code_data($f,toggle_hit) }
    }

    proc fmt_tot {hit act} {
        if {$act <= 0} { return "-" }
        return [format "%.1f%% (%d/%d)" [expr {100.0 * $hit / $act}] $hit $act]
    }

    puts "+--------------------+---------------+---------------+---------------+---------------+----------+------------------+"
    puts [format "| %-18s | %-13s | %-13s | %-13s | %-13s | %-8s | %-16s |" \
        "TOTAL (All Files)" \
        [fmt_tot $tot_s_hit $tot_s_act] \
        [fmt_tot $tot_b_hit $tot_b_act] \
        [fmt_tot $tot_c_hit $tot_c_act] \
        [fmt_tot $tot_e_hit $tot_e_act] \
        [fmt_tot $tot_f_hit $tot_f_act] \
        [fmt_tot $tot_t_hit $tot_t_act]]
    puts "+--------------------+---------------+---------------+---------------+---------------+----------+------------------+"

    # --- Functional Coverage Table ---
    puts [format "| %-108s |" "2. FUNCTIONAL COVERAGE (Covergroups)"]
    puts "+---------------------------------------------------+------------+-----------+--------------+------------------+"
    puts [format "| %-49s | %-10s | %-9s | %-12s | %-16s |" \
        "Covergroup / Coverpoint / Cross" "Type" "Bins Hit" "% Covered" "Status"]
    puts "+---------------------------------------------------+------------+-----------+--------------+------------------+"
    foreach c $cvg_order {
        puts [format "| %-49s | %-10s | %-9s | %-12s | %-16s |" \
            [string range $c 0 48] \
            $cvg_data($c,kind) \
            $cvg_data($c,bins) \
            $cvg_data($c,pct) \
            $cvg_data($c,status)]
    }
    puts "+---------------------------------------------------+------------+-----------+--------------+------------------+"

    # --- Assertion Summary Table ---
    puts [format "| %-108s |" "3. ASSERTION COVERAGE (SVA)"]
    puts "+-------------------------------------------+-------------------------+------------+------------+--------------+"
    puts [format "| %-41s | %-23s | %-10s | %-10s | %-12s |" \
        "Assertion Name" "Location" "Pass" "Fail" "Status"]
    puts "+-------------------------------------------+-------------------------+------------+------------+--------------+"
    set ast_total [llength $ast_order]
    set ast_failed 0
    foreach a $ast_order {
        set short_name [file tail $a]
        set st [expr {$ast_data($a,fail) == 0 ? "PASS" : "FAIL"}]
        if {$ast_data($a,fail) > 0} { incr ast_failed }
        puts [format "| %-41s | %-23s | %-10s | %-10s | %-12s |" \
            [string range $short_name 0 40] \
            [string range $ast_data($a,loc) 0 22] \
            $ast_data($a,pass) \
            $ast_data($a,fail) \
            $st]
    }
    puts "+-------------------------------------------+-------------------------+------------+------------+--------------+"

    # --- Cover Directive Summary Table ---
    puts [format "| %-108s |" "4. COVER DIRECTIVES (SVA cover property)"]
    puts "+-------------------------------------------+-------------------------+--------------+--------------------------+"
    puts [format "| %-41s | %-23s | %-12s | %-24s |" \
        "Cover Directive Name" "Location" "Hits" "Status"]
    puts "+-------------------------------------------+-------------------------+--------------+--------------------------+"
    set dir_covered 0
    foreach d $dir_order {
        set short_name [file tail $d]
        if {$dir_data($d,hits) > 0} { incr dir_covered }
        puts [format "| %-41s | %-23s | %-12s | %-24s |" \
            [string range $short_name 0 40] \
            [string range $dir_data($d,loc) 0 22] \
            $dir_data($d,hits) \
            $dir_data($d,status)]
    }
    puts "+-------------------------------------------+-------------------------+--------------+--------------------------+"

    # --- Overall Single-Glance Totals ---
    set dut_stmt   [expr {[info exists code_data(apb_dut.sv,stmt)]   ? $code_data(apb_dut.sv,stmt)   : "-"}]
    set dut_branch [expr {[info exists code_data(apb_dut.sv,branch)] ? $code_data(apb_dut.sv,branch) : "-"}]
    set dut_cond   [expr {[info exists code_data(apb_dut.sv,cond)]   ? $code_data(apb_dut.sv,cond)   : "-"}]
    set dut_toggle [expr {[info exists code_data(apb_dut.sv,toggle)] ? $code_data(apb_dut.sv,toggle) : "-"}]

    set dir_total [llength $dir_order]
    puts [format "| %-108s |" "5. OVERALL SUMMARY"]
    puts $sep
    puts [format "| %-108s |" "DUT (apb_dut.sv) Code    : Stmt=$dut_stmt | Branch=$dut_branch | Cond=$dut_cond | Toggle=$dut_toggle"]
    puts [format "| %-108s |" "Total Code Coverage      : $total_code_pct (All Files)"]
    puts [format "| %-108s |" "Total Functional Coverage: $cvg_total_pct (Covergroup types: $cvg_types)"]
    puts [format "| %-108s |" "Total SVA Assertions     : $ast_total total, $ast_failed failed"]
    puts [format "| %-108s |" "Total SVA Cover Directive: $dir_total_pct ($dir_covered/$dir_total covered)"]
    if {![string match "_tmp_*" [file tail $report_file]]} {
        puts [format "| %-108s |" "Detailed Report File     : $report_file"]
    }
    puts $sep
    puts ""
}
