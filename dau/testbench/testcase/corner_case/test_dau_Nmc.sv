`ifndef __test_dau_Nmc__
`define __test_dau_Nmc__

class test_dau_Nmc extends test_dau_base;

    uvm_cmdline_processor clp;
    dau_vsequence_Nmc     seq;

    `uvm_component_utils(test_dau_Nmc)

    function new(string name = "test_dau_Nmc", uvm_component parent=null);
    	super.new(name,parent);
		//set_type_override_by_type(dau_scoreboard::get_type(),dau_nmc_checker::get_type());
    endfunction: new

    virtual function void build_phase(uvm_phase phase);
    	super.build_phase(phase);
    	m_cfg.nmc_check_en  = 1'b1;
    	m_cfg.scoreboard_en = 1'b0;
    endfunction

    virtual task run_phase(uvm_phase phase);
    	super.run_phase(phase);
    	seq = dau_vsequence_Nmc::type_id::create();
    	seq.randomize;
    	seq.policy_location = "0";
    	seq.set_starting_phase(phase);
    	seq.start(m_env.m_seqr);
    endtask : run_phase

endclass:test_dau_Nmc 

`endif//__test_dau_Nmc__

