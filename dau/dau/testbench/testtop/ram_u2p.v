//==================================================================================================
// Copyright (c) 2014-2019 All rights reserved
//==================================================================================================
//  Filename      : ram_u2p.v
//  Created On    : 2021-07-12
//  Last Modified : 2021-07-12
//  Author        : Fang Tianqi
//  Company       : Axera
//
//  Description   : 1. u2p simulation model;
//                  2. u2p ,2 address, port A is for read only, port B is for
//                     write only, only one clock;
//
//==================================================================================================
module ram_u2p(
    //Inputs
    clk, ren, wen, wben, raddr, waddr,
    wdata,

    //Outputs
    rdata
);
parameter  RAM_DEPTH   = 32;
parameter  DATA_WIDTH  = 128;
parameter  WEN_BITS    = 1 ;
localparam ADDR_WIDTH  =($clog2(RAM_DEPTH)==0) ? 1: $clog2(RAM_DEPTH) ;
localparam BITS_STRIDE = DATA_WIDTH/WEN_BITS;

input                   clk;

input                   ren;
input                   wen;
input  [WEN_BITS-1:0]   wben;
input  [ADDR_WIDTH-1:0] raddr;
input  [ADDR_WIDTH-1:0] waddr;
input  [DATA_WIDTH-1:0] wdata;
output [DATA_WIDTH-1:0] rdata;

reg [DATA_WIDTH-1:0]    mem [0:RAM_DEPTH-1];
reg [DATA_WIDTH-1:0]    rdata;
integer                                         i;

// memory write
always @(posedge clk ) begin
    if(~wen) begin
        for(i = 0; i < WEN_BITS; i = i + 1) begin
            if(~wben[i]) begin
                mem[waddr][BITS_STRIDE*i+:BITS_STRIDE] <= wdata[BITS_STRIDE*i+:BITS_STRIDE];
            end
        end
    end
end
//memory read
always @(posedge clk) begin
    if(~ren) begin
      rdata[DATA_WIDTH-1:0] <= mem[raddr][DATA_WIDTH-1:0];
    end
end

// rd write same address
// synopsys translate_off
//
initial begin
    for(i = 0; i < WEN_BITS; i = i + 1) begin
            mem[waddr][BITS_STRIDE*i+:BITS_STRIDE] <= i;
    end
end

property wr_rd_diff_addr;
    @(posedge clk)
    (~ren) && (~ (&wen) ) |-> (raddr!=waddr) ;
endproperty
cannot_wr_rd_same_addr: assert property(wr_rd_diff_addr) else $display("error: don't wr and rd same addr of the dual port ram ") ;
// synopsys translate_on

endmodule
