`ifndef __test_dau_reset__
`define __test_dau_reset__

class test_dau_reset extends test_dau_base;

    uvm_cmdline_processor clp;
    dau_vsequence_Reset   seq0,seq1;

    `uvm_component_utils(test_dau_reset)

    function new(string name = "test_dau_reset", uvm_component parent=null);
    	super.new(name,parent);
    endfunction: new

    virtual function void build_phase(uvm_phase phase);
    	super.build_phase(phase);
    endfunction

    virtual task run_phase(uvm_phase phase);
    	super.run_phase(phase);

		m_env.m_scoreboard.frame_cnt_reset = 1'b1;

    	seq0 = dau_vsequence_Reset::type_id::create();
    	seq0.randomize;
    	seq0.policy_location = "0";
    	seq0.set_starting_phase(phase);

    	seq1 = dau_vsequence_Reset::type_id::create();
    	seq1.randomize;
    	seq1.policy_location = "0";
    	seq1.set_starting_phase(phase);

		phase.raise_objection(this);

    	seq0.start(m_env.m_seqr);
		
		m_env.dau_cfg_pool.queue.delete();
		dau_reset();

    	seq1.start(m_env.m_seqr);

		phase.drop_objection(this);
    endtask : run_phase

	virtual task dau_reset();
		string clk_nn_dau_force_path  ;
		string rst_nn_dau_n_force_path;
	    string clk_nn_glb_force_path  ;
		string rst_nn_glb_n_force_path;

		clk_nn_dau_force_path   = "test_top.NpuDauTop.clk_nn_dau"  ;
	    rst_nn_dau_n_force_path = "test_top.NpuDauTop.rst_nn_dau_n";
	    clk_nn_glb_force_path   = "test_top.NpuDauTop.clk_nn_glb"  ;
	    rst_nn_glb_n_force_path = "test_top.NpuDauTop.rst_nn_glb_n";

		//close clk
		api.force_clk(clk_nn_dau_force_path,1);
		api.force_clk(clk_nn_glb_force_path,1);
		api.delay_unit($urandom_range(100,200));

		//enable reset
		api.force_signal(rst_nn_dau_n_force_path,0);
		api.force_signal(rst_nn_glb_n_force_path,0);
		api.delay_unit($urandom_range(100,200));

		//release reset
		api.force_signal(rst_nn_dau_n_force_path,1);
		api.force_signal(rst_nn_glb_n_force_path,1);
		api.delay_unit($urandom_range(100,200));

		//release clk
		api.force_clk(clk_nn_dau_force_path,0);
		api.force_clk(clk_nn_glb_force_path,0);
		api.delay_unit($urandom_range(100,200));

	endtask
endclass:test_dau_reset 

`endif//__test_dau_reset__

