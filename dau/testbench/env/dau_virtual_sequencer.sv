`ifndef __dau_virtual_sequencer__
`define __dau_virtual_sequencer__

class dau_virtual_sequencer extends uvm_sequencer;

dau_env_cfg                   m_cfg;
svt_amba_system_sequencer  	   amba_sys_seqr;
CDispSequencer                 dispSqr;
svt_mem                        ocm_memory;
svt_axi_slave_agent            ocm_slave;
harness_api_handler            api;
data_mam                       ocm_data_station;
npu_dau_pool#(npu_dau_cfg)   dau_cfg_pool;
dau_cfg_coverage_collector    m_dau_cfg_coverage_collector;

`uvm_component_utils(dau_virtual_sequencer)
     
  function new (string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new
  extern virtual function void build_phase(uvm_phase phase);

endclass:dau_virtual_sequencer

function void dau_virtual_sequencer::build_phase(uvm_phase phase);
    super.build_phase(phase);

    if(!uvm_config_db#(dau_env_cfg)::get(this, "", "m_cfg", m_cfg)) begin
      `uvm_fatal("BUILD","dau env system config handler null")
    end

    if(!uvm_config_db#(harness_api_handler)::get(this, "", "api", api)) begin
        `uvm_fatal("BUILD","ahrness api handler config handler null")
    end
endfunction:build_phase

`endif//__dau_virtual_sequencer__
