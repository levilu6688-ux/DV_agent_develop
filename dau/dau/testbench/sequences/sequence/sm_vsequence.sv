`ifndef SM_VSEQUENCE__SV
`define SM_VSEQUENCE__SV


class CSmVsequence extends uvm_sequence;

  `uvm_declare_p_sequencer(CSmVsequencer)
  `uvm_object_utils(CSmVsequence)

  bit[15:0] syncJobId[2];

  function new(string name="CSmVsequence");
    super.new(name);
  endfunction

  virtual task body();
    for(int i=0;i<2;i++) begin
      automatic int k=i;
      fork
        TSmResp(k);
      join_none
    end
    wait fork;
  endtask

  virtual task TSmResp(input int euId);
    CSmTransaction smTrRcv,smTrSend;
    forever begin
      p_sequencer.smSingleSqr[euId].m_request_fifo.get(smTrRcv);
      if(smTrRcv.instrType == CSmTransaction::SYNC)
      begin
        syncJobId[euId] = smTrRcv.jobId;
        `uvm_info("SM",$sformatf("EU %0d sync jobid %0h",euId,smTrRcv.jobId),UVM_NONE)
      end
      else if(smTrRcv.instrType == CSmTransaction::WAIT)
      begin
        `uvm_info("SM",$sformatf("EU %0d wait EU %0d jobid %0h",euId,smTrRcv.targetEuId,smTrRcv.jobId),UVM_NONE)
        wait(syncJobId[smTrRcv.targetEuId]>=smTrRcv.jobId);
      end

      `uvm_do_on(smTrSend,p_sequencer.smSingleSqr[euId])
    end
  endtask
endclass

class CSmIrqVsequence extends uvm_sequence;
  `uvm_declare_p_sequencer(CSmVsequencer)
  `uvm_object_utils(CSmIrqVsequence)

  function new(string name="CSmIrqVsequence");
    super.new(name);
  endfunction

  virtual task pre_body();
    super.pre_body();
    //if(starting_phase == null)
    //  starting_phase = get_starting_phase();
    //starting_phase.raise_objection(this);
  endtask

  virtual task post_body();
    super.post_body();
    //starting_phase.drop_objection(this);
  endtask

  virtual task body();
    fork
      forever begin
        TSmDetectRdma();
	  end
	  forever begin
        TSmDetectWdma();
	  end
	join
  endtask

  virtual task TSmDetectRdma();
    CSmTransaction smTrRcv,smTrSend;
    p_sequencer.smSingleSqr[0].m_request_fifo.get(smTrRcv);
    if(smTrRcv.instrType == CSmTransaction::IRQ) begin
      `uvm_info("SM",$sformatf("Rcv Dau Irq End Job"),UVM_NONE)
      `uvm_do_on_with(smTrSend,p_sequencer.smSingleSqr[0],{instrType == CSmTransaction::IRQ;})
	end
	else if(smTrRcv.instrType == CSmTransaction::WAIT) begin
      `uvm_info("SM0",$sformatf("Rcv Dau Wait End Job"),UVM_NONE)
      `uvm_do_on_with(smTrSend,p_sequencer.smSingleSqr[0],{instrType == CSmTransaction::WAIT;})
	end
  endtask

  //virtual task TSmDetectRdma1();
  //  CSmTransaction smTrRcv,smTrSend;
  //  p_sequencer.smSingleSqr[1].m_request_fifo.get(smTrRcv);
  //  if(smTrRcv.instrType == CSmTransaction::IRQ)
  //    `uvm_info("SM",$sformatf("Rcv Teng Irq End Job"),UVM_NONE)
  //  `uvm_do_on_with(smTrSend,p_sequencer.smSingleSqr[1],{instrType == CSmTransaction::IRQ;})
  //endtask

  //virtual task TSmDetectRdma2();
  //  CSmTransaction smTrRcv,smTrSend;
  //  p_sequencer.smSingleSqr[2].m_request_fifo.get(smTrRcv);
  //  if(smTrRcv.instrType == CSmTransaction::IRQ)
  //    `uvm_info("SM",$sformatf("Rcv Teng Irq End Job"),UVM_NONE)
  //  `uvm_do_on_with(smTrSend,p_sequencer.smSingleSqr[2],{instrType == CSmTransaction::IRQ;})
  //endtask

  virtual task TSmDetectWdma();
    CSmTransaction smTrRcv,smTrSend;
    p_sequencer.smSingleSqr[1].m_request_fifo.get(smTrRcv);
    if(smTrRcv.instrType == CSmTransaction::IRQ)
      `uvm_info("SM",$sformatf("Rcv Dau Irq End Job"),UVM_NONE)
    `uvm_do_on_with(smTrSend,p_sequencer.smSingleSqr[1],{instrType == CSmTransaction::IRQ;})
  endtask





endclass


`endif
