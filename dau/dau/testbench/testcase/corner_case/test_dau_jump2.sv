`ifndef __test_dau_jump2__
`define __test_dau_jump2__

class test_dau_jump2 extends test_dau_base;

   uvm_cmdline_processor clp;
   dau_vsequence_jump2 seq;

  `uvm_component_utils(test_dau_jump2)

  function new(string name = "test_dau_jump2", uvm_component parent=null);
    super.new(name,parent);
  endfunction: new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    m_cfg.scoreboard_en         = 1'b1;
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    seq = dau_vsequence_jump2::type_id::create();
    seq.randomize;
    seq.policy_location = "0_0_0_0";
    seq.set_starting_phase(phase);
    seq.start(m_env.m_seqr);
  endtask : run_phase

endclass:test_dau_jump2 

`endif//__test_dau_jump2__

