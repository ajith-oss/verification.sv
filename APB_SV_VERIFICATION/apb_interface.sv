interface apb_interface(input logic pclk,input logic presetn);
  logic [1:0] paddr;
  logic [1:0] pwdata;
  logic penable;
  logic pwrite;
  logic pselx;
  logic [1:0] prdata;
  logic pready;
  logic pslave_error;
  
  
  clocking driver_cb @(posedge pclk);
    default input #1 output #0;
    
    output paddr;
    output pwdata;
    output penable;
    output pwrite;
    output pselx;
    input prdata;
    input pready;
    input pslave_error;
  endclocking
  
  clocking monitor_cb @(posedge pclk);
    default input #1 output #0;
  input paddr;
    input pwdata;
    input penable;
    input pwrite;
    input prdata;
    input pselx;
    input pready;
    input pslave_error;
  endclocking
  
 modport DRIVER(clocking driver_cb,input pclk,presetn);
    modport MONITOR(clocking monitor_cb,input pclk,presetn);

    property p_reset_idle;
	    @(posedge pclk)
	    (!presetn)|=>(!pselx && !penable);
    endproperty
    assert property(p_reset_idle)
    else $error("[SVA FAIL][time=%0t] pselx=%0d penable=%0d" ,$time,pselx,penable);

    property penable_wo_pselx;
	    @(posedge pclk)
	    disable iff (!presetn)
	    (penable) |-> (pselx);
    endproperty
    assert property(penable_wo_pselx)
    else $error("[SVA FAIL] penable is 1 without pselx at %0t",$time);

    property setup_state;
	    @(posedge pclk)
	    disable iff(!presetn)
	    $rose(pselx) |-> !penable;
    endproperty
    assert property(setup_state)
    else $error("[SVA FAIL] penable is high in setup state at %0t",$time);

    property setup_to_access;
	    @(posedge pclk)
	    disable iff(!presetn)
	    (pselx && !penable)|=>(pselx && penable);
    endproperty
    assert property(setup_to_access)
    else $error("[SVA FAILS] NO TRANSITION BETWEEN SETUP AND ACCESS STATE AT %0t",$time);

    property hold_state;
	    @(posedge pclk)
	    disable iff(!presetn)
	    (pselx && penable && !pready)|=>(pselx && penable);
    endproperty
    assert property(hold_state)
    else $error("[SVA FAIL] NO WAIT STATE AT %0t",$time);

    property access_done;
	    @(posedge pclk)
	    disable iff(!presetn)
	    (pselx && penable && pready)|=> (!penable);
    endproperty
    assert property(access_done)
    else $error("[SVA FAIL] AFTER COMPLETION OF DATA PENABLE STILL HIGH AT %0t",$time);

    property stable_access;
	    @(posedge pclk)
	    disable iff(!presetn)
	    (pselx && (!penable||!pready))|=>($stable(paddr) && $stable(pwrite) && (!pwrite|| $stable(pwdata)));
    endproperty
    assert property(stable_access)
    else $error("[SVA FAIL] SIGNALS CHANGING DURING THE ACCESS STATE %0t",$time);

    property p_cntrl_no_x;
	    @(posedge pclk)
	    disable iff(!presetn)
	    !$isunknown({pselx,penable});
    endproperty
    assert property(p_cntrl_no_x)
    else $error ("[SVA FAIL] SIGNAL HAS SOME UNKNOWN VALUES AT %0t",$time);

    property for_write_no_x;
	    @(posedge pclk)
	    disable iff(!presetn)
	    (pselx)|->(!$isunknown({paddr,pwrite})) &&(!pwrite|| !$isunknown({pwdata}));
    endproperty
    assert property(for_write_no_x)
    else $error("[SVA FAIL] WHILE PSELX IS HIGH PADDR|PWRITE|PWDATA IS UNKONOWN AT %0t",$time);

    property pready_no_x;
	    @(posedge pclk)
	    disable iff(!presetn)
	    (pselx && penable)|->(!$isunknown({pready}));
    endproperty
    assert property(pready_no_x)
    else $error("[SVA FAIL] pready is unknown during access state at %0t",$time);

    property prdata_no_x;
	    @(posedge pclk)
	    disable iff(!presetn)
	    (pselx && penable && pready && !pwrite) |->!$isunknown({prdata});
    endproperty
    assert property(prdata_no_x)
    else $error("[SVA FAIL] prdata is unknown at read completion at %0t",$time);

  /* property presetn_no_x;
	    @(posedge pclk)
	    (!presetn) |->!$isunknown({pselx,penable});
    endproperty
    assert property(presetn_no_x)
    else $error("[SVA FAIL] signal is unknown during presetn at %0t",$time);*/
   property p_cov_setup_access;
	   @(posedge pclk)
	   disable iff(!presetn)
	   (pselx && !penable) ##1 (pselx && penable);
   endproperty
   cov_setup_access:cover property(p_cov_setup_access);

   property p_cov_pwrite_wait;
	   @(posedge pclk)
	   disable iff(!presetn)
	   (pselx && pwrite && !penable)                       
      ##1 (pselx && pwrite && penable && !pready)[*1:$]##1 (pselx && pwrite && penable && pready);  
   endproperty
   cov_pwrite:cover property(p_cov_pwrite_wait);

   property p_cov_rd_wait;
	   @(posedge pclk)
	   disable iff(!presetn)
	   (pselx && !pwrite && !penable)                         
    ##1 (pselx && !pwrite && penable && !pready)[*1:$] ##1 (pselx && !pwrite && penable && pready);     
   endproperty
   cov_rd:cover property(p_cov_rd_wait);

   property p_cov_wait_state;
	   @(posedge pclk)
	   disable iff(!presetn)
	   (pselx && !penable) ##1 (pselx && penable && !pready) [*1:$] ##1 (pselx && penable && pready);
   endproperty
   cov_wait:cover property(p_cov_wait_state);

   property p_cov_after_access_setup_state;
	   @(posedge pclk)
	   disable iff(!presetn)
	   (pselx && penable && pready) ##1 (pselx && !penable);
   endproperty
   cov_setup:cover property( p_cov_after_access_setup_state);

   property p_cov_after_access_idle_state;
	   @(posedge pclk)
	   disable iff(!presetn)
	   (pselx && penable && pready) ##1 (!pselx && !penable);
   endproperty
   cov_idle:cover property( p_cov_after_access_idle_state);
















endinterface
