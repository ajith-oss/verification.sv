 class apb_sequence extends uvm_sequence;
  `uvm_object_utils(apb_sequence)

  function new(string name="apb_sequence");
    super.new(name);
  endfunction
  
    apb_sequence_item seqi;
  task body();
    repeat(5) begin
  seqi=apb_sequence_item::type_id::create("seqi");
     
   wait_for_grant();
    if (!seqi.randomize())
      `uvm_error("SEQ", "Randomization failed")
     seqi.print();
  send_request(seqi);
   wait_for_item_done();
   end 
  endtask
  
endclass
