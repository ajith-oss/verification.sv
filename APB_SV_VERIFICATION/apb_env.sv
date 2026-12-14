class apb_env;
	apb_genrator gen;
	apb_bfm bfm;
	apb_monitor mon;
	apb_scoreboard scr;

function new();
gen=new();
bfm=new();
mon=new();
scr=new();
endfunction
task run();
	fork	       	
	gen.run();
	bfm.run();
	mon.run();
	scr.run();
join	
endtask
	

endclass

