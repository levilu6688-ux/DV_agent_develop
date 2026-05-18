`ifndef SM_INTERFACE__SV
`define SM_INTERFACE__SV


interface IEuInterface(input clk,
                       input rst_n
                     );


logic npu_sm_eu_valid;
logic[31:0] npu_sm_eu_data;
logic npu_sm_eu_ready;
logic npu_sm_eu_error;

task TSmSendResp(bit ready);
  @(posedge clk);
  npu_sm_eu_ready  <= ready;
endtask

task TSetSmInitialResp(bit ready);
  npu_sm_eu_ready  <= 1'b0;
endtask

task TSampleCmd(output bit[31:0] cmd);
  forever begin
    @(posedge clk);
    if(npu_sm_eu_valid) begin
      	cmd = npu_sm_eu_data;
    	$display("get cmd=%h",cmd);
      	break;
    end
  end
endtask

task TWaitValidIdle();
  @(negedge npu_sm_eu_valid);
endtask

endinterface


interface ISmInterface(input clk,
                       input rst_n
                     );


IEuInterface  mEuIf[2](clk,rst_n);

function virtual IEuInterface FGetEuIf(int idx);
  case(idx) 
    0: FGetEuIf = mEuIf[0];
    1: FGetEuIf = mEuIf[1];
  endcase
endfunction

task TWait(input int cycleNum);
  repeat(cycleNum) @(posedge clk);
endtask

endinterface


`endif
