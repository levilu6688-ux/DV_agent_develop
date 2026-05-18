`ifndef SM_VSEQUENCER__SV
`define SM_VSEQUENCER__SV


class CSmVsequencer extends uvm_sequencer;

  `uvm_component_utils(CSmVsequencer)

  CSmSingleSequencer smSingleSqr[2];

	function new(string name="CSmVsequencer", uvm_component parent);
		super.new(name,parent);
  endfunction
endclass
`endif
