interface apb_interface(input logic pclk,input logic presetn);
  logic [1:0] paddr;
  logic [1:0] pwdata;
  logic penable;
  logic pwrite;
  logic pselx;
  logic [1:0] prdata;
  logic pready;
  logic pslave_error;
  
  
  clocking driver_cb @(posedge pclk);
    default input #1 output #0;
    
    output paddr;
    output pwdata;
    output penable;
    output pwrite;
    output pselx;
    input prdata;
    input pready;
    input pslave_error;
  endclocking
  
  clocking monitor_cb @(posedge pclk);
    default input #1 output #0;
  input paddr;
    input pwdata;
    input penable;
    input pwrite;
    input prdata;
    input pselx;
    input pready;
    input pslave_error;
  endclocking
  
  modport DRIVER(clocking driver_cb,input pclk,presetn);
    modport MONITOR(clocking monitor_cb,input pclk,presetn);
endinterface
