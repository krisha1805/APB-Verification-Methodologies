class apb_env extends uvm_env;

    `uvm_component_utils(apb_env)
	//virtual apb_if vif;
    apb_agent      agt;
    apb_scoreboard sb;
 	apb_subscriber cov;


    function new(
        string name = "apb_env",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction


    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        agt = apb_agent::type_id::create("agt", this);
        sb  = apb_scoreboard::type_id::create("sb", this);
      	cov = apb_subscriber::type_id::create("cov", this);

    endfunction


   function void connect_phase(uvm_phase phase);

    super.connect_phase(phase);

    agt.mon.ap.connect(sb.analysis_imp);

    agt.mon.ap.connect(cov.analysis_export);

endfunction

endclass