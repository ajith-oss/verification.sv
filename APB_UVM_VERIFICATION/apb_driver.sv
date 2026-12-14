`define DRIVER_INTF viff.DRIVER.driver_cb
class apb_driver extends uvm_driver#(apb_sequence_item);
  `uvm_component_utils(apb_driver)
  function new(string name="apb_driver",uvm_component parent=null);
    super.new(name,parent);
  endfunction

  apb_sequence_item tx;
  virtual apb_interface viff;
    function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
   if(!uvm_config_db#(virtual apb_interface)::get(this,"","vif",viff))
      	`uvm_fatal(get_type_name(),"interface not set before doing set do get");
      
  endfunction
  
  virtual task run_phase(uvm_phase phase);
    if(viff.presetn==0)begin
      `DRIVER_INTF.pselx   <= 1'b0;
        `DRIVER_INTF.penable <= 1'b0;
        `DRIVER_INTF.paddr   <= '0;
        `DRIVER_INTF.pwdata  <= '0;
        `DRIVER_INTF.pwrite  <= 1'b0;
    end
        // Wait until reset is deasserted
        wait(viff.presetn === 1'b1);
    forever begin
    seq_item_port.get_next_item(tx);
       `uvm_info("DRIVER", $sformatf("Driving to DUT: ADDR=0x%0h, WDATA=0x%0h, PWRITE=%0b",
                  tx.paddr, tx.pwdata, tx.pwrite), UVM_LOW)
    driver_logic();
    seq_item_port.item_done();
    end
  endtask
      
  
  task driver_logic();
    @(`DRIVER_INTF);
      `DRIVER_INTF.penable<=0;
    `DRIVER_INTF.paddr<=tx.paddr;
    `DRIVER_INTF.pwdata<=tx.pwdata;
    `DRIVER_INTF.pwrite<=tx.pwrite;
    `DRIVER_INTF.pselx<=1'b1;
    @(`DRIVER_INTF);
        `DRIVER_INTF.penable <= 1'b1;

        // Wait for slave pready
        do begin
          @(`DRIVER_INTF);
        end while (`DRIVER_INTF.pready !== 1'b1);
    
    tx.prdata=`DRIVER_INTF.prdata;
    tx.pslave_error=`DRIVER_INTF.pslave_error;
    tx.pready=`DRIVER_INTF.pready;
     `DRIVER_INTF.pselx   <= 1'b0;
        `DRIVER_INTF.penable <= 1'b0;
  endtask
    
endclass
