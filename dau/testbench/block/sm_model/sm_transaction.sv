`ifndef SM_TRANSACTION__SV
`define SM_TRANSACTION__SV


class CSmTransaction extends uvm_sequence_item;

  typedef enum bit[3:0] {IRQ=1,SYNC=2,WAIT=3,FEND=4} instrTypeEnum;

  rand instrTypeEnum instrType;
  bit[27:0] irqRsv;
  bit[15:0] jobId;
  bit[5:0]  euId;
  bit[5:0]  syncRsv;
  bit[5:0]  targetEuId;
  bit[21:0] frameEndRsv;

  `uvm_object_utils_begin(CSmTransaction)
    `uvm_field_enum(instrTypeEnum,instrType,UVM_DEFAULT)
    if(instrType == IRQ)
      `uvm_field_int(irqRsv,UVM_DEFAULT)
    if(instrType == SYNC)
    begin
      `uvm_field_int(jobId,UVM_DEFAULT)
      `uvm_field_int(euId,UVM_DEFAULT)
      `uvm_field_int(syncRsv,UVM_DEFAULT)
    end
    if(instrType == WAIT)
    begin
      `uvm_field_int(euId,UVM_DEFAULT)
      `uvm_field_int(targetEuId,UVM_DEFAULT)
    end
    if(instrType == FEND)
    begin
      `uvm_field_int(frameEndRsv,UVM_DEFAULT)
      `uvm_field_int(targetEuId,UVM_DEFAULT)
    end
  `uvm_object_utils_end

  function new(string name ="CSmTransaction");
    super.new(name);
  endfunction

  function void CCustUnpack(bit[31:0] data);
    case(data[3:0])
      IRQ: begin this.instrType = IRQ; this.irqRsv = data[31:4]; end
      SYNC: begin this.instrType = SYNC; this.jobId = data[19:4]; this.euId = data[25:20]; this.syncRsv = data[31:26]; end
      WAIT: begin this.instrType = WAIT; this.jobId = data[31:4]; this.euId = data[25:20]; this.targetEuId = data[31:26]; end
      FEND: begin this.instrType = FEND; this.frameEndRsv = data[25:4]; this.targetEuId = data[31:26]; end
    endcase
  endfunction

endclass




`endif


