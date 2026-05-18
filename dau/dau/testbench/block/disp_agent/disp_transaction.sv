`ifndef DISP_TRANSACTION__SV
`define DISP_TRANSACTION__SV

class CDispTransaction extends uvm_sequence_item;

  bit[10:0] addr;
  bit[31:0] wdata;

  rand bit[7:0]  idle_cycle;

  `uvm_object_utils_begin(CDispTransaction)
    `uvm_field_int(addr,UVM_DEFAULT)
    `uvm_field_int(wdata,UVM_DEFAULT)
    `uvm_field_int(idle_cycle,UVM_DEFAULT)
  `uvm_object_utils_end


  function new(string name="CDispTransaction");
    super.new(name);
  endfunction
endclass


`endif
