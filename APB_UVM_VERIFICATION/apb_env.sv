class apb_env extends uvm_env;
  `uvm_component_utils(apb_env)
 
  function new(string name="apb_env",uvm_component parent=null);
    super.new(name,parent);
  endfunction
   apb_agent agy;
  apb_scoreboard scr;
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  agy=apb_agent::type_id::create("agy",this);
  scr=apb_scoreboard::type_id::create("scr",this); 
  endfunction
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agy.mon.mon_port.connect(scr.scr_port);
  endfunction
endclass
