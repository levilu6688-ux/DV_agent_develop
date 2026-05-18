`ifndef __tb_harness__
`define __tb_harness__

`include "dau_if.sv"

interface tb_harness(input clk,input rst_n);

	import uvm_pkg::*;
	`include "uvm_macros.svh"
	import dau_env_pkg::*;
	
	dau_if dau_if(clk,rst_n);
	event cfgBin_done;
	
	`include "dut_connect.sv"
	
	`include "dau_cycle_model.sv"
	
	task harness_wait_rstn(bit value = 1'b1);
	    while(rst_n !== value)begin
	        @(posedge clk);
	    end
	endtask
	
	task harness_delay_clk(input bit[31:0] cnt = 1);
	    repeat(cnt)begin @(posedge clk); end
		$display("cnt=%d",cnt);
	endtask
	
	task harness_delay_unit(input bit[31:0] cnt = 1);
	    repeat(cnt)begin #1ns; end
	endtask
	
	
	task harness_wait_wdma_idle(string msg="");
	    `uvm_info("harness_wait_wdma_idle",$sformatf("%0s waiting wdma idle ...",msg),UVM_MEDIUM)
	    while(dau_if.dau_internal_if.wdma_idle !== 1'b1)begin
	        @(posedge clk);
	    end
	    `uvm_info("harness_wait_wdma_idle",$sformatf("%0s wdma idle detected ...",msg),UVM_MEDIUM)
	endtask
	
	task harness_wait_wdma_busy(string msg="");
	    `uvm_info("harness_wait_wdma_busy",$sformatf("%0s waiting wdma busy...",msg),UVM_MEDIUM)
	
	    while(dau_if.dau_internal_if.wdma_idle !== 1'b0)begin
	        @(posedge clk);
	    end
	    `uvm_info("harness_wait_wdma_busy",$sformatf("%0s wdma busy detected...",msg),UVM_MEDIUM)
	endtask
	
	task harness_wait_eu_idle(string msg="");
	    `uvm_info("harness_wait_eu_idle",$sformatf("%0s waiting eu idle ...",msg),UVM_MEDIUM)
	    while(dau_if.dau_internal_if.all_eu_idle !== 1'b1)begin
	        @(posedge clk);
	    end
	    `uvm_info("harness_wait_eu_idle",$sformatf("%0s eu idle detected ...",msg),UVM_MEDIUM)
	endtask
	
	task harness_wait_eu_busy(string msg="");
	    `uvm_info("harness_wait_eu_busy",$sformatf("%0s waiting eu busy ...",msg),UVM_MEDIUM)
	
	    while(dau_if.dau_internal_if.all_eu_idle !== 1'b0)begin
	        @(posedge clk);
	    end
	    `uvm_info("harness_wait_eu_busy",$sformatf("%0s eu busy detected...",msg),UVM_MEDIUM)
	endtask
	
	task harness_set_npu_duty(bit npu_duty);
		@(posedge clk);
		uvm_hdl_force("test_top.NpuDauTop.npu_duty",npu_duty);
	endtask
	
	task harness_get_crc_dump_tdata(output bit[35:0] crc_dump_tdata);
		while(1) begin
			@(posedge clk);
			if(dau_if.dau_internal_if.crc_dump_tvalid) begin
				crc_dump_tdata = dau_if.dau_internal_if.crc_dump_tdata;
	    		`uvm_info("harness_get_crc_dump_tdata",$sformatf("crc_dump_tdata=%h",crc_dump_tdata),UVM_MEDIUM)
				break;
			end
		end
	endtask
	
	task harness_wait_irq(output bit rst);
	    rst = ~rst_n;
	endtask
	
	function void harness_register_display(string file_name);
	    dau_if.dau_internal_if.register_display(file_name);
	endfunction
	
	
	task harness_force_wait_rstn(bit value);
	    string force_path;
	    force_path = "test_top.NpuDauTop.rst_nn_dau_n";
	    if(value)uvm_hdl_force(force_path,1);
	    else uvm_hdl_force(force_path,0);
	endtask
	
	task harness_force_clk(string path,bit value);
	    if(value)uvm_hdl_force(path,0);
	    else uvm_hdl_release(path);
	endtask
	
	task harness_force_signal(string path,bit value);
	    if(value)uvm_hdl_force(path,1);
	    else uvm_hdl_force(path,0);
	endtask
	
	task harness_wait_intr(bit value);
	    `uvm_info("harness_wait_intr","waiting eu intr...",UVM_MEDIUM)
	    while(dau_if.dau_internal_if.intr_error !== value)begin
	        @(posedge clk);
	    end
	    `uvm_info("harness_wait_intr","eu intr detected...",UVM_MEDIUM)
	endtask
	
	
	class harness_api_base; 
	    string name;
	    function new(string name);
	        this.name = name;
	    endfunction
	endclass:harness_api_base
	
	class harness_api extends harness_api_base implements harness_api_handler;
	    uvm_event  npu_dau_wdma_idle_ev   ;
	    uvm_event  npu_dau_wdma_busy_ev   ;
	    uvm_event  npu_dau_eu_idle_ev   ;
	    uvm_event  npu_dau_eu_busy_ev   ;
	
	    function new(string name);
	        super.new(name);
	        npu_dau_wdma_idle_ev    = uvm_event_pool::get_global("npu_dau_wdma_idle_ev");
	        npu_dau_wdma_busy_ev    = uvm_event_pool::get_global("npu_dau_wdma_busy_ev");
	        npu_dau_eu_idle_ev      = uvm_event_pool::get_global("npu_dau_eu_idle_ev");
	        npu_dau_eu_busy_ev      = uvm_event_pool::get_global("npu_dau_eu_busy_ev");
	    endfunction
	
	    virtual task force_rstn(bit value = 1'b1);
	        harness_force_wait_rstn(value);
	    endtask
	
	    virtual task force_signal(string path ,bit value = 1'b1);
	        harness_force_signal(path,value);
	    endtask
	
	    virtual task force_clk(string path ,bit value = 1'b1);
	        harness_force_clk(path,value);
	    endtask
	
	    virtual task wait_rstn(bit value = 1'b1);
	        harness_wait_rstn(value);
	    endtask
	
	    virtual task delay_clk(input bit[31:0] cnt = 1);
	        harness_delay_clk(cnt);
	    endtask
	
	    virtual task delay_unit(input bit[31:0] cnt = 1);
	        harness_delay_unit(cnt);
	    endtask
	
	    virtual task wait_wdma_idle(string msg="");
	        harness_wait_wdma_idle(msg);
	        npu_dau_wdma_idle_ev.trigger();      
	        harness_delay_clk(1);
	    endtask
	
	    virtual task wait_wdma_busy(string msg="");
	        harness_wait_wdma_busy(msg);
	        npu_dau_wdma_busy_ev.trigger();      
	    endtask
	
	    virtual task wait_eu_idle(string msg="");
	        harness_wait_eu_idle(msg);
	        npu_dau_eu_idle_ev.trigger();      
	        harness_delay_clk(1);
	    endtask
	
	    virtual task wait_eu_busy(string msg="");
	        harness_wait_eu_busy(msg);
	        npu_dau_eu_busy_ev.trigger();      
	    endtask
	
	    virtual task wait_intr(bit value);
	        harness_wait_intr(value);
	    endtask
	
		virtual task set_npu_duty(bit npu_duty);
			harness_set_npu_duty(npu_duty);
		endtask
	
		virtual task get_crc_dump_tdata(output bit[35:0] crc_dump_tdata);
			harness_get_crc_dump_tdata(crc_dump_tdata);
		endtask
	
	    virtual function void register_display(string file_name);
	        harness_register_display(file_name);
	    endfunction 
	endclass:harness_api 
	
	harness_api api;
	
	initial begin
	   api = new("harness_api"); 
	end
	
	function void set_dau_if(string path = "",string name = "");
	    uvm_config_db #(virtual dau_if)::set(null,path,name,dau_if);
	endfunction
	
	function void set_harness_api(string path = "",string name = "");
	    uvm_config_db#(harness_api_handler)::set(null,path,name,api);
	endfunction

endinterface:tb_harness

`endif//__tb_harness__
