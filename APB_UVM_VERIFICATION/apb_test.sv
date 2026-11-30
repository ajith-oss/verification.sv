class apb_test extends uvm_test;
  `uvm_component_utils(apb_test)
  
  function new(string name="apb_test",uvm_component parent=null);
    super.new(name,parent);
  endfunction
  apb_env env;
  apb_sequence seq;
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env=apb_env::type_id::create("env",this);
    seq=apb_sequence::type_id::create("seq",this);
  endfunction
   function void end_of_elaboration_phase(uvm_phase phase);
    uvm_top.print_topology();
  endfunction
  
  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    seq.start(env.agy.seqr);
    #20;
    phase.drop_objection(this);
  endtask
  
endclass
