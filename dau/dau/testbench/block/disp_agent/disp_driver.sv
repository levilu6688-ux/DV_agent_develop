`ifndef DISP_DRIVER__SV
`define DISP_DRIVER__SV

class CDispDriver extends uvm_driver #(CDispTransaction);

  virtual IDispInterface dispVif;

  uvm_analysis_port#(CDispTransaction) mReqPort;

  `uvm_component_utils(CDispDriver)

  function new(string name="CDispDriver", uvm_component parent);
  	super.new(name, parent);
    mReqPort = new("mReqPort",this);
  endfunction

  function void build_phase(uvm_phase phase);
  	super.build_phase(phase);
  	if(!uvm_config_db#(virtual IDispInterface)::get(this, "", "dispVif", dispVif)) begin
      `uvm_fatal(get_type_name(), "virtual interface dispVif not get!")
  	end
  endfunction : build_phase

  task run_phase(uvm_phase phase);
  	super.run_phase(phase);
      dispVif.reset();
      @(posedge dispVif.rst_n);
      repeat(20)@(posedge dispVif.clk);
  	  forever begin
  	  	seq_item_port.get_next_item(req); 

        TDrvDispSig(req);

  	  	seq_item_port.item_done();
      end
  endtask

  task TDrvDispSig(CDispTransaction tr);
    //@(posedge dispVif.clk);
    @(negedge dispVif.clk);
    dispVif.dsptch_regs_wen <= 1'b1;
    dispVif.dsptch_regs_wdata <= tr.wdata;
    dispVif.dsptch_regs_waddr <= tr.addr;
    @(negedge dispVif.clk);
    //@(posedge dispVif.clk);
    //@(posedge dispVif.clk);
    dispVif.dsptch_regs_wen <= 1'b0;
  endtask

endclass

`endif


