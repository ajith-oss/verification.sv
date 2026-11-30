`define MONITOR_INTF viff.MONITOR.monitor_cb
class apb_monitor extends uvm_monitor;
  `uvm_component_utils(apb_monitor)
  apb_sequence_item tx;
 virtual apb_interface viff;
  uvm_analysis_port #(apb_sequence_item) mon_port;
  function new(string name="apb_monitor",uvm_component parent=null);
    super.new(name,parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
     mon_port = new("mon_port", this);
    
    if(!uvm_config_db#(virtual apb_interface)::get(this,"","vif",viff))
      	`uvm_fatal(get_type_name(),"interface not set before doing set do get")
  endfunction 
  
  task run_phase(uvm_phase phase);
    forever begin
          monitor_logic();
        end
      endtask
   task monitor_logic();
    @(`MONITOR_INTF);
     if (`MONITOR_INTF.pselx === 1'b1 && `MONITOR_INTF.penable === 1'b1 && `MONITOR_INTF.pready === 1'b1) begin
    tx=new();
    tx.paddr=`MONITOR_INTF.paddr;
    tx.pwdata=`MONITOR_INTF.pwdata;
    tx.penable=`MONITOR_INTF.penable;
    tx.pwrite=`MONITOR_INTF.pwrite;
    tx.pselx=`MONITOR_INTF.pselx;
    tx.prdata=`MONITOR_INTF.prdata;
    tx.pready=`MONITOR_INTF.pready;
    tx.pslave_error=`MONITOR_INTF.pslave_error;
     `uvm_info("MONITOR", $sformatf("Sampled from DUT: ADDR=0x%0h, PWRITE=%0b, WDATA=0x%0h, RDATA=0x%0h",
                tx.paddr, tx.pwrite, tx.pwdata, tx.prdata), UVM_LOW)
    mon_port.write(tx);
     end
  endtask
endclass
