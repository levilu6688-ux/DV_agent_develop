`ifndef __dau_env_pkg__
`define __dau_env_pkg__

package dau_env_pkg;

import uvm_pkg::*;
`include "uvm_macros.svh"

import svt_uvm_pkg::*;
import svt_amba_uvm_pkg::*; 
import data_mam_pkg::*;
import PDispPackage::*;
import PSmPackage::*;
import dau_cfg_pkg::*;
import c_stimulus_pkg::*;

interface class harness_api_handler;
    pure virtual task wait_rstn(bit value = 1'b1);
    pure virtual task delay_clk(input bit[31:0] cnt = 1);
    pure virtual task delay_unit(input bit[31:0] cnt = 1);
    pure virtual task wait_wdma_busy(string msg="");
    pure virtual task wait_wdma_idle(string msg="");
    pure virtual task wait_eu_idle(string msg="");
    pure virtual task wait_eu_busy(string msg="");
    pure virtual function void register_display(string file_name);
    pure virtual task force_rstn(bit value = 1'b1);
    pure virtual task force_signal(string path ,bit value = 1'b1);
    pure virtual task force_clk(string path ,bit value = 1'b1);
    pure virtual task wait_intr(bit value);
	pure virtual task set_npu_duty(bit npu_duty);
	pure virtual task get_crc_dump_tdata(output bit[35:0] crc_dump_tdata);
endclass



`include "cust_svt_amba_system_configuration.sv"
`include "dau_env_cfg.sv"
`include "dau_scoreboard.sv"
`include "dau_virtual_sequencer.sv"
`include "dau_nmc_checker.sv"  
`include "dau_crc_mux_checker.sv"  
`include "dau_env.sv"


endpackage:dau_env_pkg

`endif//__dau_env_pkg__
