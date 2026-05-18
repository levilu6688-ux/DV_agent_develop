`ifndef __clk_gen_mdl__
`define __clk_gen_mdl__

class random_c;
rand bit[63:0]  r_value = 0;
endclass


module clk_gen_mdl (clk_out, clk_in, clk_en, clk_bps, clk_period, clk_delay, clk_duty_cycle);
timeunit 			1ns;
timeprecision 1ps;

input   	clk_in;
output  	clk_out;
input    	clk_en;
input 		clk_bps;
input[31:0] clk_period;
input[31:0] clk_delay;
input[6:0]  clk_duty_cycle;


//-------------------------------------------------------------
//----------------parameter of initial status------------------
//-------------------------------------------------------------


//-------------------------------------------------------------
//----------------parameter of initial status------------------
//-------------------------------------------------------------


//-------------------------------------------------------------
//----------------parameter of glitch--------------------------
parameter GLITCH_EN = 0;
parameter GLITCH_RATIO = 1000;
parameter CLK_GLITCH_WIDTH = 0.02;
//-------------------------------------------------------------

//-------------------------------------------------------------
//----------------parameter of jitter--------------------------
parameter JITTER_EN = 0;
parameter JITTER_LIMIT = 100;
parameter JITTER_CYCLE = 1000;
//-------------------------------------------------------------

logic[15:0]       jitter_cnt = 0;
int       				jitter_limit = JITTER_LIMIT;
int       				jitter_cycle = JITTER_CYCLE;
int       				jitter_array[];
bit 							jitter_odd_f = 0;
longint           jitter_r_value = 0;
bit               jitter_f = 0;


bit[63:0]         glitch_period_ps;
real              glitch_period_ns;
bit[63:0]  				glitch_pos_ps = 0;
real              glitch_pos_ns;
assign            glitch_period_ps = GLITCH_RATIO * clk_period;
assign            glitch_period_ns = glitch_period_ps / 1000.0;
bit               glitch_f;

bit           		clk_init_state;
wire 							clk_out;
reg       				clk_out_gen;
reg               clk_ref;
wire      				clk_bps;
random_c  		    clk_random;
semaphore 				clk_semaphore;

//the ideal period of phase high and low
real      				clk_phase_ih, clk_phase_il;
//the actual period of phase high and low
real      				clk_phase_ah, clk_phase_al;
real      				clk_phase1, clk_phase2;

real	    				jitter_phase_l = 0, jitter_phase_h = 0;
real              jitter_sum = 0;
real      				clk_delay_t;
assign    				clk_phase_ih = clk_period*clk_duty_cycle/100/1000.0;
assign    				clk_phase_il = clk_period/1000.0 - clk_phase_ih;
assign    				clk_phase_ah = JITTER_EN ? (clk_phase_ih+jitter_phase_h) : clk_phase_ih;
assign    				clk_phase_al = JITTER_EN ? (clk_phase_il+jitter_phase_l) : clk_phase_il;
assign    				clk_phase1 = clk_init_state ? clk_phase_al : clk_phase_ah;
assign    				clk_phase2 = clk_init_state ? clk_phase_ah : clk_phase_al;
assign    				clk_delay_t = clk_delay/1000.0;



//assign    clk_out = clk_bps ? clk_in : clk_out_gen;
assign    clk_out =  clk_out_gen;


reg       clk_gen_active;
reg       glitch_status = 0;

initial begin
  clk_semaphore = new(1);
  if(JITTER_EN) begin
    jitter_array = new[JITTER_CYCLE];
  end
  clk_random = new();
  assert(clk_random.randomize());
  clk_init_state = clk_random.r_value % 2;
  $display("[%m] clock initial state is randomized to: %0d", clk_init_state);
  clk_init_state = 0;
  glitch_f = 0;
end


task clk_init_ctrl();
  clk_out_gen = clk_init_state;
  clk_ref = clk_init_state;
  clk_gen_active = 0;
  wait(clk_en == 1);
  #clk_delay_t clk_gen_active = 1;
endtask

task clk_gen_toggle();
  wait(clk_gen_active == 1);
  $display("[%m] @ %0t: CLOCK_ACTIVATED", $realtime);
  $display("[%m] @ %0t: clock period = %0d, duty cycle = %0d", $realtime, clk_period, clk_duty_cycle);
  #clk_phase1;
  while(1) begin
    clk_semaphore.get(1);
    clk_out_gen = ~clk_out_gen;
    clk_ref = ~clk_ref;
    clk_semaphore.put(1);
    //clk_semaphore.put(1);
    #clk_phase1;
    clk_semaphore.get(1);
    clk_out_gen = ~clk_out_gen;
    clk_ref = ~clk_ref;
    clk_semaphore.put(1);
    #clk_phase2;
  end
endtask




//add glitch
task add_glitch();
  while(GLITCH_EN) begin
    clk_random = new();
    assert(clk_random.randomize());
    glitch_f = ~glitch_f;
    glitch_pos_ps = clk_random.r_value % glitch_period_ps;
    glitch_pos_ns = glitch_pos_ps / 1000.0;
    #glitch_pos_ns;
    clk_semaphore.get(1);
    glitch_status = 1;
    clk_out_gen = ~clk_out_gen;
    clk_semaphore.put(1);
    #CLK_GLITCH_WIDTH;
    clk_semaphore.get(1);
    clk_out_gen = ~clk_out_gen;
    #0 glitch_status = 0;
    clk_semaphore.put(1);
    if(glitch_period_ns - glitch_pos_ns - CLK_GLITCH_WIDTH > 0) begin
      #(glitch_period_ns - glitch_pos_ns - CLK_GLITCH_WIDTH);
    end
  end
endtask


task jitter_random_sv();
  int i;
  jitter_odd_f = jitter_cycle % 2;
  clk_random = new();
  assert(clk_random.randomize());
  $cast(jitter_r_value, clk_random.r_value);
  for(i=0;i<jitter_cycle/2;i++) begin
    jitter_array[i] = $random(jitter_r_value[31:0]) % jitter_limit;  //$random takes 32 bits only
  end
  if(jitter_odd_f) begin
    jitter_array[i] = 0;
    i++;
  end
  for(int i=0;i<jitter_cycle;i++) begin:jitter_loop
    jitter_array[i] = jitter_array[i-jitter_cycle/2-jitter_odd_f]*(-1);
  end
endtask


//add jitter
task jitter_count(); begin
  while(JITTER_EN) begin
    @(posedge clk_ref)
    if(jitter_cnt == (JITTER_CYCLE - 1)) begin
       jitter_cnt <= 0;
       jitter_f <= ~jitter_f;
    end
    else begin
      jitter_cnt <= jitter_cnt + 1;
    end
  end
end
endtask


task jitter_gen();
  while(JITTER_EN) begin
    @(posedge clk_ref);
    if(jitter_cnt == 0) begin
       jitter_random_sv();
    end
    jitter_phase_h <= jitter_array[jitter_cnt]/1000.0*clk_duty_cycle/100;
    jitter_phase_l <= jitter_array[jitter_cnt]/1000.0*(100-clk_duty_cycle)/100;
    jitter_sum = jitter_sum + jitter_array[jitter_cnt]/1000.0;
  end
endtask

task add_jitter();
  fork
    jitter_gen();
    jitter_count();
  join_none
endtask


initial begin
  while(1) begin
    clk_init_ctrl();
    fork : clk_gen_process
      clk_gen_toggle();
      add_glitch();
      add_jitter();
    join_none
    @(negedge clk_en);
    disable fork;
  end
end


endmodule


module clk_divider(clk_in,clk_out,clk_div,clk_en);
input clk_in;
input clk_en;
input [31:0]clk_div;
output reg clk_out;

integer counter;

initial begin
    counter=0;
    clk_out=0;
end


always @(posedge clk_in)begin
    if(clk_en)begin
        if(counter<(clk_div/2-1))begin
            counter++;
        end
        else begin
            counter=0;
            clk_out=~clk_out;
        end
    end
end

endmodule


`endif//__clk_gen_mdl__
