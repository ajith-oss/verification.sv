`include "apb_top.sv"
module apb_test_tb;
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
   initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
      end
 
  initial begin
    uvm_config_db#(virtual apb_interface)::set(null, "*", "vif", vif);
    run_test("apb_test");
  end
endmodule
