`define MONITOR_INTF vih.MONITOR.monitor_cb

class apb_monitor;
	virtual apb_interface vih;
	apb_transaction tx;


	covergroup apb_cg;
		option.per_instance=1;
		cp_addr : coverpoint tx.paddr {bins a[]={[0:3]};}
		cp_write : coverpoint tx.pwrite {bins WR={1}; bins RD={0};}

		cp_wdata:coverpoint tx.pwdata iff (tx.pwrite) {bins d[]={[0:3]};}
		cp_rdata:coverpoint tx.prdata iff (!tx.pwrite) {bins d[]={[0:3]};}

	//	cp_err:coverpoint tx.pslave_error {bins OK ={0}; bins ERR={1};}

		 cp_rw_trans: coverpoint tx.pwrite {
          bins wr_to_wr = (1 => 1);
          bins wr_to_rd = (1 => 0);
          bins rd_to_wr = (0 => 1);
          bins rd_to_rd = (0 => 0);
        }
		
		cx_addr_rw : cross cp_addr,cp_write;

	endgroup
	 
		      



	function new();
		apb_cg =new();
	endfunction
	task run();
			vih=apb_config_db::viff;
		forever begin
	tx=new();
	monitor_logic();
end
endtask
task monitor_logic();
	do begin
       @(`MONITOR_INTF);
end while(!(`MONITOR_INTF.pselx && `MONITOR_INTF.penable && `MONITOR_INTF.pready)); 
 
    tx.paddr=`MONITOR_INTF.paddr;
    tx.pwrite=`MONITOR_INTF.pwrite;
    tx.pwdata=`MONITOR_INTF.pwdata;
    if(!tx.pwrite) begin
	    tx.prdata=`MONITOR_INTF.prdata;
    end else begin
	    tx.prdata='0;
    end
    tx.pready=`MONITOR_INTF.pready;
    tx.pslave_error=`MONITOR_INTF.pslave_error;
    apb_cg.sample();
    apb_config_db::mon2scr.put(tx);
  
	
endtask
endclass
