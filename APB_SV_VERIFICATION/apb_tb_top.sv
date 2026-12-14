module apb_tb_top;
  bit pclk;
  bit presetn;
  always #5 pclk=~pclk;
  initial begin
    presetn=0; 
    #10 presetn=1;
  end
 
  apb_slave apb_dut(
    .pclk(vif.pclk),
    .presetn(vif.presetn),
    .paddr(vif.paddr),
    .pwdata(vif.pwdata),
    .penable(vif.penable),
    .pwrite(vif.pwrite),
    .pselx(vif.pselx),
    .prdata(vif.prdata),
    .pready(vif.pready),
  .pslave_error(vif.pslave_error));
 
  apb_interface vif(pclk,presetn);

  apb_base_test       t1;
  apb_write_only_test wo_t;
  apb_read_only_test  ro_t;
  apb_write_read_test wr_t;
  apb_mixed_test      mix_t;
  initial begin
	  apb_config_db::viff=vif;
	  #1;
	  if($test$plusargs("WRITE_ONLY")) begin
		  wo_t=new();
		  t1=wo_t;
	  end
	  else if($test$plusargs("READ_ONLY")) begin
		  ro_t=new();
		  t1=ro_t;
	  end
	  else if($test$plusargs("MIXED")) begin
		  mix_t=new();
		  t1=mix_t;
	  end
	  else begin
		 wr_t=new();
		 t1=wr_t;
	  end
	  t1.run();
  end
  initial begin 
	  #5000 $finish;
  end
  endmodule
