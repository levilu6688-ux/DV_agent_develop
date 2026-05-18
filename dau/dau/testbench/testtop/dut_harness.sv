`ifndef __dut_harness__
`define __dut_harness__

module dut_harness(clk,rst_n);
input                       clk;
input                       rst_n;


//ram_u2p#(
//         .RAM_DEPTH(48),   
//         .DATA_WIDTH(256),  
//         .WEN_BITS(32)    
//        ) dau_mcode_ram0();
//
//ram_u2p#(
//         .RAM_DEPTH(48),   
//         .DATA_WIDTH(256),  
//         .WEN_BITS(32)    
//        ) dau_rdma_ram0();
//
//ram_u2p#(
//         .RAM_DEPTH(48),   
//         .DATA_WIDTH(256),  
//         .WEN_BITS(32)    
//        )  dau_trans0_line0();
	NPU_SYS_dau0_trans0_line_mem_wrap dau0_trans0_line0();
	NPU_SYS_dau0_rdma_ram_mem_wrap    dau0_rdma_ram0();
	NPU_SYS_dau0_mcode_ram_mem_wrap   dau0_mcode_ram0();

endmodule

`endif //__dut_harness__
