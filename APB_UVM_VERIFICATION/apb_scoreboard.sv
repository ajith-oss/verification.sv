class apb_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(apb_scoreboard)
 
  uvm_analysis_imp #(apb_sequence_item,apb_scoreboard) scr_port;

  bit [7:0] mem [7:0];
   apb_sequence_item apb_queue[$];
  apb_sequence_item pkt;
  function new(string name="apb_scoreboard",uvm_component parent=null);
    super.new(name,parent);
  endfunction
   function void build_phase(uvm_phase phase);
        super.build_phase(phase);
  
        scr_port = new("scr_port", this);
      endfunction
   virtual function void write(apb_sequence_item pkt);
        `uvm_info("SCOREBOARD", $sformatf("Transaction Received -> ADDR=0x%0h | WRITE=%0b | WDATA=0x%0h | RDATA=0x%0h",
                  pkt.paddr, pkt.pwrite, pkt.pwdata, pkt.prdata), UVM_LOW)
     
    apb_queue.push_front(pkt);
   endfunction
 
  virtual task run_phase(uvm_phase phase);
    forever begin
      wait(apb_queue.size()>0);
    pkt=apb_queue.pop_back();
      pkt.print();
      if(pkt.pwrite==1 && pkt.penable==1) begin
        mem[pkt.paddr]=pkt.pwdata;
        $display("apb_write_operation");
    end
      else begin
        if(mem[pkt.paddr]==pkt.prdata && pkt.penable==1)
          begin
            $display("apb_read_operation_matched");
              $display("FOR ADDRESS=%d,golden_dut_data=%d,Real_dut_data=%d",pkt.paddr,mem[pkt.paddr],pkt.prdata);
          end
        else
          begin
            $display("apb_read_opearation_not_matched");
                          $display("FOR ADDRESS=%d,golden_dut_data=%d,Real_dut_data=%d",pkt.paddr,mem[pkt.paddr],pkt.prdata);
          end
      end
    end
  endtask
endclass
