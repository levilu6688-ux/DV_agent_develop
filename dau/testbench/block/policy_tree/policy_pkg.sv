`ifndef __policy_pkg__
`define __policy_pkg__

package policy_pkg;

import uvm_pkg::*;
`include "uvm_macros.svh"

import svt_uvm_pkg::*;
import svt_amba_uvm_pkg::*; 
import cl::*;

interface class policy_handler;
    pure virtual function void set_policy(int id0=0,int id1=0,int id2=0);
    pure virtual function void remap();
endclass

`include "policy_base.sv"
`include "policy_list.sv"
`include "policy_queue.sv"
`include "policy_tree_node.sv"
`include "policy_tree.sv"

endpackage:policy_pkg

`endif//__policy_pkg__
