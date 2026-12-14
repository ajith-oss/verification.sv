typedef enum int {WR_RD=0, WRITE_ONLY=1, READ_ONLY=2,MIXED=3} gen_mode_e;
class apb_genrator;
	apb_transaction trans;
	int repeat_count =50;
	event bfm_event;
	gen_mode_e mode=WR_RD; //default

	task run();
		repeat(repeat_count) begin
			case(mode)
                WRITE_ONLY: begin
                    trans = new();
                    if (!trans.randomize() with {pwrite == 1'b1;})
                        $error("WRITE_ONLY randomization failed");
                    apb_config_db::gen2bfm.put(trans);
                    ->bfm_event;
                end

                READ_ONLY: begin
                    trans = new();
                    if (!trans.randomize() with {pwrite == 1'b0;})
                        $error("READ_ONLY randomization failed");
                    apb_config_db::gen2bfm.put(trans);
                    ->bfm_event;
                end
                WR_RD: begin
                    //write
                    trans = new();
                    if (!trans.randomize() with {pwrite == 1'b1;})
                        $error("WR_RD write randomization failed");
                    apb_config_db::gen2bfm.put(trans);
                    ->bfm_event;

                    //read
                    trans = new();
                    if (!trans.randomize() with {pwrite == 1'b0;})
                        $error("WR_RD read randomization failed");
                    apb_config_db::gen2bfm.put(trans);
                    ->bfm_event;
                end
                MIXED: begin
                    trans = new();
                    if (!trans.randomize())
                        $error("MIXED randomization failed");
                    apb_config_db::gen2bfm.put(trans);
                    ->bfm_event;
                end
endcase
end
endtask
		
endclass

