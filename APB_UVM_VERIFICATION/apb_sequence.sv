typedef enum int {WR_RD=0, WRITE_ONLY=1, READ_ONLY=2,MIXED=3} gen_mode_e;
 
class apb_sequence extends uvm_sequence;
  `uvm_object_utils(apb_sequence)

  function new(string name="apb_sequence");
    super.new(name);
  endfunction
  int repeat_count=10;
  	gen_mode_e mode=WR_RD;
  
    apb_sequence_item seqi;
  task body();
    repeat(repeat_count) begin
	    case(mode)
WR_RD:begin
  seqi=apb_sequence_item::type_id::create("seqi");
     
   wait_for_grant();
    if (!seqi.randomize()with {pwrite == 1'b1;})
      `uvm_error("WR_RD", "Randomization failed")
     seqi.print();
  send_request(seqi);
   wait_for_item_done();

   seqi=apb_sequence_item::type_id::create("seqi");
     
   wait_for_grant();
    if (!seqi.randomize()with {pwrite == 1'b0;})
      `uvm_error("WR_RD", "Randomization failed")
     seqi.print();
  send_request(seqi);
   wait_for_item_done();
   end

   WRITE_ONLY:begin
    seqi=apb_sequence_item::type_id::create("seqi");
     
   wait_for_grant();
    if (!seqi.randomize()with {pwrite ==1'b1;})
      `uvm_error("SEQ", "Randomization failed")
     seqi.print();
  send_request(seqi);
   wait_for_item_done();
   end
   READ_ONLY:begin
    seqi=apb_sequence_item::type_id::create("seqi");
     
   wait_for_grant();
    if (!seqi.randomize() with {pwrite==1'b0;})
      `uvm_error("SEQ", "Randomization failed")
     seqi.print();
  send_request(seqi);
   wait_for_item_done();
   end
   MIXED:begin
    seqi=apb_sequence_item::type_id::create("seqi");
     
   wait_for_grant();
    if (!seqi.randomize())
      `uvm_error("SEQ", "Randomization failed")
     seqi.print();
  send_request(seqi);
   wait_for_item_done();
end





endcase

   end 
 

  endtask
  
endclass
