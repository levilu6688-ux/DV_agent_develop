`ifndef __test_dau_DmaBitToggle__
`define __test_dau_DmaBitToggle__

class test_dau_DmaLineMax3Highbit extends test_dau_base;

   uvm_cmdline_processor      clp;
   dau_vsequence_DmaBitToggle seq;

  `uvm_component_utils(test_dau_DmaLineMax3Highbit)

  function new(string name = "test_dau_DmaLineMax3Highbit", uvm_component parent=null);
    super.new(name,parent);
  endfunction: new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    m_cfg.scoreboard_en         = 1'b1;
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    seq = dau_vsequence_DmaBitToggle::type_id::create();
    seq.randomize;
	seq.frame_num=2;
    seq.policy_location = "0_0_0_0";
	seq.dma_policy_s = "line_max3_highbit";
	seq.toggle_bit = 'h8000;
    seq.set_starting_phase(phase);
    seq.start(m_env.m_seqr);
  endtask : run_phase

endclass:test_dau_DmaLineMax3Highbit

class test_dau_DmaLineMax3 extends test_dau_base;

   uvm_cmdline_processor      clp;
   dau_vsequence_DmaBitToggle seq;

  `uvm_component_utils(test_dau_DmaLineMax3)

  function new(string name = "test_dau_DmaLineMax3", uvm_component parent=null);
    super.new(name,parent);
  endfunction: new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    m_cfg.scoreboard_en         = 1'b1;
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    seq = dau_vsequence_DmaBitToggle::type_id::create();
    seq.randomize;
	seq.frame_num=2;
    seq.policy_location = "0_0_0_0";
	seq.dma_policy_s = "line_max3";
	seq.toggle_bit = 'h7fff;
    seq.set_starting_phase(phase);
    seq.start(m_env.m_seqr);
  endtask : run_phase

endclass:test_dau_DmaLineMax3

class test_dau_DmaLineMax2 extends test_dau_base;

   uvm_cmdline_processor      clp;
   dau_vsequence_DmaBitToggle seq;

  `uvm_component_utils(test_dau_DmaLineMax2)

  function new(string name = "test_dau_DmaLineMax2", uvm_component parent=null);
    super.new(name,parent);
  endfunction: new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    m_cfg.scoreboard_en         = 1'b1;
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    seq = dau_vsequence_DmaBitToggle::type_id::create();
    seq.randomize;
	seq.frame_num=2;
    seq.policy_location = "0_0_0_0";
	seq.dma_policy_s = "line_max2";
	seq.toggle_bit = 'hffff;
    seq.set_starting_phase(phase);
    seq.start(m_env.m_seqr);
  endtask : run_phase

endclass:test_dau_DmaLineMax2

class test_dau_DmaLineMax1 extends test_dau_base;

   uvm_cmdline_processor      clp;
   dau_vsequence_DmaBitToggle seq;

  `uvm_component_utils(test_dau_DmaLineMax1)

  function new(string name = "test_dau_DmaLineMax1", uvm_component parent=null);
    super.new(name,parent);
  endfunction: new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    m_cfg.scoreboard_en         = 1'b1;
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    seq = dau_vsequence_DmaBitToggle::type_id::create();
    seq.randomize;
	seq.frame_num=2;
    seq.policy_location = "0_0_0_0";
	seq.dma_policy_s = "line_max1";
	seq.toggle_bit = 'hffff;
    seq.set_starting_phase(phase);
    seq.start(m_env.m_seqr);
  endtask : run_phase
endclass:test_dau_DmaLineMax1

class test_dau_DmaByteMax extends test_dau_base;

   uvm_cmdline_processor      clp;
   dau_vsequence_DmaBitToggle seq;

  `uvm_component_utils(test_dau_DmaByteMax)

  function new(string name = "test_dau_DmaByteMax", uvm_component parent=null);
    super.new(name,parent);
  endfunction: new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    m_cfg.scoreboard_en         = 1'b1;
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    seq = dau_vsequence_DmaBitToggle::type_id::create();
    seq.randomize;
	seq.frame_num=2;
    seq.policy_location = "0_0_0_0";
	seq.dma_policy_s = "bytes_max";
	seq.toggle_bit = 'h100000;
    seq.set_starting_phase(phase);
    seq.start(m_env.m_seqr);
  endtask : run_phase
endclass:test_dau_DmaByteMax

`endif//__test_dau_DmaBitToggle__

