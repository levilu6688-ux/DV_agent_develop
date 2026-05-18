`ifndef __c_stimulus_pkg__
`define __c_stimulus_pkg__

package c_stimulus_pkg;

import uvm_pkg::*;
`include "uvm_macros.svh"

import dau_cfg_pkg::*;       //npu_dau_cfg_t type class imported

/*  +++++++++++++++++++++++++++++++++++++++++++++
 *  ++++   MCODE GENERATOR DPI FUNCTION  ++
 *  +++++++++++++++++++++++++++++++++++++++++++++ */
import "DPI-C" context function void dau_memory_copy(input chandle mc,inout bit[64-1:0] data_array[]);

import "DPI-C" context function chandle create_mcode();
import "DPI-C" context function void get_mcode_size(input chandle mc,inout int size);
import "DPI-C" context function chandle dau_cmds_gen_wrapper(
                                                              input chandle mc_0,
                                                              input chandle mc_1,
                                                              input chandle mc_2,
                                                              input npu_dau_cfg_t cfg
                                                             );

/*  +++++++++++++++++++++++++++++++++++++++
 *  ++++   REF MODEL DPI FUNCTION  ++
 *  +++++++++++++++++++++++++++++++++++++++ */
import "DPI-C" context function dau_cmodel_wrapper(input npu_dau_cfg_t cfg,chandle memory_ocm);
import "DPI-C" function chandle dau_cmodel_memory_ocm_allocate(input int unsigned size);
import "DPI-C" function void dau_cmodel_memory_ocm_DeAllocate(chandle memory);
import "DPI-C" function void dau_cmodel_memory_ocm_init(chandle memory,inout bit[8-1:0]array[]);
import "DPI-C" function void dau_cmodel_memory_ocm_snapshot(chandle memory,inout bit[8-1:0]array[]);



import "DPI-C" function int unsigned crc32_sv(inout bit[8-1:0]data[],input int unsigned ini);


`include "MapPidToSeqHandler.sv"

endpackage:c_stimulus_pkg

`endif//__c_stimulus_pkg__
