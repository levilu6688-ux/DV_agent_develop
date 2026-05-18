`ifndef __test_dau_reg_scan__
`define __test_dau_reg_scan__

class test_dau_reg_scan extends test_dau_base;

   uvm_cmdline_processor clp;
   dau_vsequence_reg_scan seq;

  `uvm_component_utils(test_dau_reg_scan)

  function new(string name = "test_dau_reg_scan", uvm_component parent=null);
    super.new(name,parent);
  endfunction: new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    m_cfg.scoreboard_en = 1'b0;
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    seq = dau_vsequence_reg_scan::type_id::create();
    seq.randomize;
    seq.policy_location = "0_1_1_3";
    seq.set_starting_phase(phase);
    seq.start(m_env.m_seqr);
  endtask : run_phase

endclass:test_dau_reg_scan 

`endif//__test_dau_reg_scan__

