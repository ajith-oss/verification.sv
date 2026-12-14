`define MONITOR_INTF viff.MONITOR.monitor_cb
class apb_monitor extends uvm_monitor;
  `uvm_component_utils(apb_monitor)
  apb_sequence_item tx;
 virtual apb_interface viff;
  uvm_analysis_port #(apb_sequence_item) mon_port;
    function void build_phase(uvm_phase phase);
    super.build_phase(phase);
     if(!uvm_config_db#(virtual apb_interface)::get(this,"","vif",viff))
      	`uvm_error(get_type_name(),"interface not set before doing set do get")
endfunction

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
	function new(string name ,uvm_component parent);
    super.new(name,parent);
      mon_port = new("mon_port", this);
        apb_cg=new();
  endfunction

	 
  
  task run_phase(uvm_phase phase);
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
    tx.penable=`MONITOR_INTF.penable;
    if(!tx.pwrite) begin
	    tx.prdata=`MONITOR_INTF.prdata;
    end else begin
	    tx.prdata='0;
    end
    tx.pready=`MONITOR_INTF.pready;
    tx.pslave_error=`MONITOR_INTF.pslave_error;
  
    
    
     `uvm_info("MONITOR", $sformatf("Sampled from DUT: ADDR=0x%0h, PWRITE=%0b, WDATA=0x%0h, RDATA=0x%0h",
                tx.paddr, tx.pwrite, tx.pwdata, tx.prdata), UVM_LOW)
		  apb_cg.sample();
    mon_port.write(tx);
  endtask
endclass
