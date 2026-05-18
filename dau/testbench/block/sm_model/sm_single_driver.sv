`ifndef SM_SINGLE_DIRVER__SV
`define SM_SINGLE_DIRVER__SV


class CSmSingleDriver extends uvm_driver#(CSmTransaction);

  `uvm_component_utils(CSmSingleDriver)

  uvm_analysis_port#(CSmTransaction) mReqPort;
  virtual IEuInterface euVif;
  bit[3:0] euId;
  bit smReady;

  function new(string name="CSmSingleDriver",uvm_component parent);
    super.new(name,parent);
    mReqPort = new("mReqPort",this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db#(virtual IEuInterface)::get(this,"","euVif",euVif))
      `uvm_fatal($sformatf("CSmSingleDriver_%0d",euId),"Cannot get eu interface")
  endfunction

  task reset_phase(uvm_phase phase);
  	super.reset_phase(phase);
  	`uvm_info(get_name(), "Enter reset_phase ... ", UVM_NONE)
  	phase.raise_objection(this);
    euVif.TSetSmInitialResp(0);
  	phase.drop_objection(this);
  endtask : reset_phase
  
  task post_reset_phase(uvm_phase phase);
  	phase.raise_objection(this);
    wait(euVif.rst_n);
  	phase.drop_objection(this);
  endtask

  task run_phase(uvm_phase phase);
    int sm_lut_group_finish_flag;
  	super.run_phase(phase);
  	//phase.raise_objection(this);
    fork
  	  forever begin
  	  	seq_item_port.get_next_item(req);
		if(req.instrType == 3) begin  // sync wait
		  `uvm_info("SM","Sm wait for event: lut_group_finish", UVM_NONE)
		  forever begin
            if(lut_group_finish.size()>0) begin
              sm_lut_group_finish_flag = lut_group_finish.pop_front();
			  break;
			end
			else begin
              @(posedge euVif.clk);
			end
		  end
		  $display("Sm getted event: lut_group_finish");
        end
        TSendResp();
        seq_item_port.item_done();
      end
      forever begin
        TSmSample();
      end
	  forever begin
        @(posedge euVif.clk);
		if(euVif.npu_sm_eu_error===1'b1) begin
          `uvm_error("SM","npu_sm_eu_error===1'b1, fail")
		  break;
		end
	  end
    join
  	//phase.drop_objection(this);
  endtask

  task TSmSample();
    bit[31:0] cmd;
    CSmTransaction smTransaction;
    smTransaction = CSmTransaction::type_id::create("smTransaction");
    euVif.TSampleCmd(cmd);
    //smTransaction.unpack_ints(cmd);
    smTransaction.CCustUnpack(cmd);
    `uvm_info("Cmd Sample",$sformatf("Sample SM Rcv Instr :\n%s",smTransaction.sprint()),UVM_NONE);
    mReqPort.write(smTransaction);
    euVif.TWaitValidIdle();
  endtask

  task TSendResp();
    smReady = ~smReady;
    euVif.TSmSendResp(smReady);
  endtask

endclass
`endif
