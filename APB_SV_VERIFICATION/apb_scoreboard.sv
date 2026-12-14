class apb_scoreboard;
  apb_transaction tx;
  bit [1:0] ref_mem [0:3];
  int pass_count=0;
  int fail_count=0;

  function new();
    foreach (ref_mem[i]) ref_mem[i] = 2'b00;
  endfunction

  task run();
    forever begin
      apb_config_db::mon2scr.get(tx);
      if (tx.pwrite == 1'b1) begin
        ref_mem[tx.paddr] = tx.pwdata;
        $display("[scb] [time=%0t] [WRITE]  addr=%0d pwdata=%0d", $time, tx.paddr, tx.pwdata);
      end else begin
	      if (tx.prdata === ref_mem[tx.paddr]) begin
		pass_count++;
          $display("[scb] [time=%0t] [READ PASS] addr=%0d expected=%0d actual=%0d  pass_count=%0d fail_count=%0d", $time, tx.paddr, ref_mem[tx.paddr], tx.prdata, pass_count, fail_count);
  end else begin
	  fail_count++;
          $display("[scb] [time=%0t] [READ FAIL]  addr=%0d expected=%0d actual=%0d pass_count=%0d fail_count=%0d", $time, tx.paddr, ref_mem[tx.paddr], tx.prdata, pass_count, fail_count);
      end
      end
    end
  endtask
endclass
