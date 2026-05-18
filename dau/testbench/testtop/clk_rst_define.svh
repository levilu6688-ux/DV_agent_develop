`ifndef __clk_rst_define__
`define __clk_rst_define__

class Cclk_delay;
   static int seed = 0;
   static function automatic bit[5:0] GetDelay();
      seed++;
      return $urandom(seed);
   endfunction
endclass:Cclk_delay

`define clk_define(clk_signal,period) \
wire ``clk_signal``; \
bit ``clk_signal``_en; \
clk_gen_mdl #(.JITTER_EN(0), .GLITCH_EN(0)) clk_gen_``clk_signal``(\
                  .clk_out        (``clk_signal``  ),\
                  .clk_in         (1'b1            ),\
                  .clk_en         (``clk_signal``_en),\
                  .clk_bps        (1'b0            ),\
                  .clk_period     (``period``      ),\
                  .clk_delay      (0               ),\
                  .clk_duty_cycle (7'd50           )\
                  );


`define reset_define(signal,clk_name0)         \
reg ``signal``; \
initial begin                         \
   signal = 0;                        \
    ``clk_name0``_en = 1'b0;\
   #(1ns*(Cclk_delay::GetDelay()+10));\
   signal = 1;                        \
   #(1ns*(Cclk_delay::GetDelay()+10));\
    ``clk_name0``_en = 1'b1;\
end

`endif//__clk_rst_define__
