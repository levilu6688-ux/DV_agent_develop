`ifndef DISP_PACKAGE__SV
`define DISP_PACKAGE__SV

`include "disp_interface.sv"
package PDispPackage;

import uvm_pkg::*;
`include "uvm_macros.svh"

`include "disp_transaction.sv"
`include "disp_sequencer.sv"
`include "disp_driver.sv"
`include "disp_agent.sv"

endpackage
`endif
