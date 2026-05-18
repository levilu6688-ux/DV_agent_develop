`ifndef __test_dau_McodeCrcError__
`define __test_dau_McodeCrcError__

class test_dau_McodeCrcError extends test_dau_base;

    uvm_cmdline_processor clp;
    dau_vsequence_McodeCrcError seq;

    `uvm_component_utils(test_dau_McodeCrcError)

    function new(string name = "test_dau_McodeCrcError", uvm_component parent=null);
    	super.new(name,parent);
    endfunction: new

    virtual function void build_phase(uvm_phase phase);
    	super.build_phase(phase);
    	m_cfg.scoreboard_en = 1'b1;
    endfunction

    virtual task run_phase(uvm_phase phase);
    	super.run_phase(phase);
    	seq = dau_vsequence_McodeCrcError::type_id::create();
    	seq.randomize;
    	seq.policy_location = "0";
    	seq.set_starting_phase(phase);
    	seq.start(m_env.m_seqr);
    endtask : run_phase

endclass:test_dau_McodeCrcError 

`endif//__test_dau_McodeCrcError__

