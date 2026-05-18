`ifndef __test_dau_ComputeStartError__
`define __test_dau_ComputeStartError__

class test_dau_ComputeStartError extends test_dau_base;

    uvm_cmdline_processor           clp;
    dau_vsequence_ComputeStartError seq;

    `uvm_component_utils(test_dau_ComputeStartError)

    function new(string name = "test_dau_ComputeStartError", uvm_component parent=null);
    	super.new(name,parent);
    endfunction: new

    virtual function void build_phase(uvm_phase phase);
    	super.build_phase(phase);
    	m_cfg.scoreboard_en = 1'b1;
				uvm_config_db #(string)::set(null,
                         {get_full_name(),".","m_env.amba_system_env.axi_system[0].slave[2].sequencer*"},
                          "axi_slv_bus_senario",
                          "CAxiSlaveReadAllZeroResp"
                        );
    endfunction

    virtual task run_phase(uvm_phase phase);
    	super.run_phase(phase);
    	seq = dau_vsequence_ComputeStartError::type_id::create();
    	seq.randomize;
    	seq.policy_location = "0";
    	seq.set_starting_phase(phase);
    	seq.start(m_env.m_seqr);
    endtask : run_phase

endclass:test_dau_ComputeStartError 

`endif//__test_dau_ComputeStartError__

