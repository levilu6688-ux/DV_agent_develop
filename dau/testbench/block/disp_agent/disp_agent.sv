`ifndef DISP_AGENT__SV
`define DISP_AGENT__SV


class CDispAgent extends uvm_agent;

  `uvm_component_utils(CDispAgent)

  CDispSequencer mSqr;
  CDispDriver    mDrv;
  //uvm_analysis_export#(CDispTransaction) mExport;

  function new(string name, uvm_component parent);
  	super.new(name, parent);
    //mExport = new("mExport",this);
  endfunction : new

  function void build_phase(uvm_phase phase);
	  super.build_phase(phase);

    mSqr = CDispSequencer::type_id::create("mSqr",this);
    mDrv = CDispDriver::type_id::create("mDrv",this);
  endfunction : build_phase

  function void connect_phase(uvm_phase phase);
	  super.connect_phase(phase);
    mDrv.seq_item_port.connect(mSqr.seq_item_export);
    mDrv.mReqPort.connect(mSqr.m_request_export);
    //mDrv.mReqPort.connect(mExport);
  endfunction : connect_phase

endclass
`endif
