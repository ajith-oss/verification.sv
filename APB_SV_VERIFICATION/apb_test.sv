class apb_base_test;
	apb_env env;
	function new();
		env=new();
	endfunction
virtual	task run();
		env.run();
		#10000;
	endtask
endclass
	class apb_write_read_test extends apb_base_test;
		function new();
			super.new();
		endfunction
		task run();
			env.gen.mode=WR_RD;
			env.gen.repeat_count=5;
			super.run();
		endtask
	endclass

	class apb_write_only_test extends apb_base_test;
		function new();
			super.new();
		endfunction
		task run();
			env.gen.mode=WRITE_ONLY;
			env.gen.repeat_count=10;
			super.run();
		endtask
	endclass

	class apb_read_only_test extends apb_base_test;
		function new();
			super.new();
		endfunction
	 task run();
			env.gen.mode=READ_ONLY;
			env.gen.repeat_count=10;
			super.run();
		endtask
	endclass

	class apb_mixed_test extends apb_base_test;
		function new();
			super.new();
		endfunction
		 task run();
			env.gen.mode=MIXED;
			env.gen.repeat_count=15;
			super.run();
		endtask
	endclass




