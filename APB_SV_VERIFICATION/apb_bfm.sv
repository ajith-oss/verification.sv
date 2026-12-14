`define DRIVER_INTF vih.DRIVER.driver_cb 
class apb_bfm;
	virtual apb_interface vih;
	apb_transaction tx;


task run();
		vih=apb_config_db::viff;
	 `DRIVER_INTF.pselx   <= 1'b0;
      `DRIVER_INTF.penable <= 1'b0;
      `DRIVER_INTF.pwrite  <= 1'b0;
      `DRIVER_INTF.paddr   <= '0;
      `DRIVER_INTF.pwdata  <= '0;
      wait (vih.DRIVER.presetn === 1'b1);
	forever begin
	apb_config_db::gen2bfm.get(tx);
	driver_logic();
end
endtask	
task driver_logic();
	 @(`DRIVER_INTF);
	 `DRIVER_INTF.pselx<=1;
	 `DRIVER_INTF.penable<=0;
	`DRIVER_INTF.paddr<=tx.paddr;
	`DRIVER_INTF.pwrite<=tx.pwrite;
	if(tx.pwrite==1'b1)
	`DRIVER_INTF.pwdata<=tx.pwdata;
@(`DRIVER_INTF);
`DRIVER_INTF.penable<=1'b1;
 do begin
        @(`DRIVER_INTF);
      end while (`DRIVER_INTF.pready !== 1'b1);
	tx.pready=`DRIVER_INTF.pready;
	tx.pslave_error=`DRIVER_INTF.pslave_error;
	if(tx.pwrite==0)
		tx.prdata=`DRIVER_INTF.prdata;


	 `DRIVER_INTF.pselx<=0;
	 `DRIVER_INTF.penable<=0;


	
	

endtask
endclass

