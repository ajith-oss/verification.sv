class apb_base_test extends uvm_test;
  `uvm_component_utils(apb_base_test)
  apb_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_env::type_id::create("env", this);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction
endclass


class apb_write_read_test extends apb_base_test;
  `uvm_component_utils(apb_write_read_test)
  apb_sequence seq_wr_rd;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seq_wr_rd = apb_sequence::type_id::create("seq_wr_rd");
    seq_wr_rd.mode = WR_RD;
    `uvm_info("TEST", $sformatf("Mode selected: %s", seq_wr_rd.mode.name()), UVM_LOW)
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    seq_wr_rd.start(env.agy.seqr);
    #20;
    phase.drop_objection(this);
  endtask
endclass


class apb_write_only_test extends apb_base_test;
  `uvm_component_utils(apb_write_only_test)
  apb_sequence seq_wr_only;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seq_wr_only = apb_sequence::type_id::create("seq_wr_only");
    seq_wr_only.mode = WRITE_ONLY;
    `uvm_info("TEST", $sformatf("Mode selected: %s", seq_wr_only.mode.name()), UVM_LOW)
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    seq_wr_only.start(env.agy.seqr);
    #20;
    phase.drop_objection(this);
  endtask
endclass


class apb_mixed_test extends apb_base_test;
  `uvm_component_utils(apb_mixed_test)
  apb_sequence seq_mixed;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seq_mixed = apb_sequence::type_id::create("seq_mixed");
    seq_mixed.mode = MIXED;
    `uvm_info("TEST", $sformatf("Mode selected: %s", seq_mixed.mode.name()), UVM_LOW)
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    seq_mixed.start(env.agy.seqr);
    #20;
    phase.drop_objection(this);
  endtask
endclass


class apb_read_only_test extends apb_base_test;
  `uvm_component_utils(apb_read_only_test)
  apb_sequence seq_rd_only;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seq_rd_only = apb_sequence::type_id::create("seq_rd_only");
    seq_rd_only.mode = READ_ONLY;
    `uvm_info("TEST", $sformatf("Mode selected: %s", seq_rd_only.mode.name()), UVM_LOW)
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    seq_rd_only.start(env.agy.seqr);
    #20;
    phase.drop_objection(this);
  endtask
endclass
