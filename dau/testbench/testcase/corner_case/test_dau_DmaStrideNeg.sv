`ifndef __test_dau_DmaStrideNeg__
`define __test_dau_DmaStrideNeg__

class test_dau_DmaStrideNeg extends test_dau_base;

   uvm_cmdline_processor      clp;
   dau_vsequence_DmaStrideNeg seq;

  `uvm_component_utils(test_dau_DmaStrideNeg)

  function new(string name = "test_dau_DmaStrideNeg", uvm_component parent=null);
      super.new(name,parent);
  endfunction: new

  virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
  endfunction

  virtual task run_phase(uvm_phase phase);
      super.run_phase(phase);
      seq = dau_vsequence_DmaStrideNeg::type_id::create();
      seq.randomize;
	  seq.policy_location = "0";//root
      seq.set_starting_phase(phase);
      seq.start(m_env.m_seqr);
  endtask : run_phase

endclass:test_dau_DmaStrideNeg 

`endif//__test_dau_DmaStrideNeg__

