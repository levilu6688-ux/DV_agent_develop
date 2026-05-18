`ifndef DISP_SEQUENCER__SV
`define DISP_SEQUENCER__SV

class CDispSequencer extends uvm_sequencer #(CDispTransaction);

	`uvm_component_utils(CDispSequencer)

  uvm_analysis_export #(CDispTransaction) m_request_export;
  uvm_tlm_analysis_fifo #(CDispTransaction) m_request_fifo;
	
	function new(string name="CDispSequencer", uvm_component parent);
		super.new(name,parent);
    m_request_fifo = new("m_request_fifo", this);
    m_request_export = new("m_request_export", this);
	endfunction // new

	virtual function void build_phase(uvm_phase phase);
		`uvm_info("build_phase", "Entered...", UVM_LOW)
		super.build_phase(phase);
		`uvm_info("build_phase", "Exiting...", UVM_LOW)
	endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    m_request_export.connect(m_request_fifo.analysis_export);
  endfunction
endclass

`endif 
