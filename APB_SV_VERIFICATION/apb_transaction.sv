class apb_transaction;
	rand bit [1:0] paddr;
	rand bit [1:0] pwdata;
	bit penable;
	rand bit pwrite;
        bit pselx;
	bit [1:0] prdata;
	bit pready;
	bit pslave_error;

constraint wr_rd{pwrite dist{1:=50, 0:=50};}
/*	function void print();
		$display("--------------------------------------");
		$display("paddr=%d",paddr);
		$display("pwdata=%d",pwdata);
		$display("penable=%d",penable);
	        $display("pwrite=%d",pwrite);
		$display("pselx=%d",pselx);
		$display("prdata=%d",prdata);
		$display("pready=%d",pready);
		$display("pslave_error=%d",pslave_error);
			$display("--------------------------------------");

	endfunction */


   



endclass
