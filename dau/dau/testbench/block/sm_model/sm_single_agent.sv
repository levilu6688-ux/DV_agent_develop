`ifndef SM_SINGLE_AGENT__SV
`define SM_SINGLE_AGENT__SV


class CSmSingleAgent extends uvm_agent;

  `uvm_component_utils(CSmSingleAgent)

  CSmSingleSequencer mSqr;
  CSmSingleDriver    mDrv;
  //uvm_analysis_export#(CSmTransaction) mExport;

  function new(string name, uvm_component parent);
  	super.new(name, parent);
    //mExport = new("mExport",this);
  endfunction : new

  function void build_phase(uvm_phase phase);
	  super.build_phase(phase);

    mSqr = CSmSingleSequencer::type_id::create("mSqr",this);
    mDrv = CSmSingleDriver::type_id::create("mDrv",this);
  endfunction : build_phase

  function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
    mDrv.seq_item_port.connect(mSqr.seq_item_export);
    mDrv.mReqPort.connect(mSqr.m_request_export);
    //mDrv.mReqPort.connect(mExport);
  endfunction : connect_phase

endclass
`endif
