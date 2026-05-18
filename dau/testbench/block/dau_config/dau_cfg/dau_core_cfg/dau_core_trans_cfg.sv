`ifndef __dau_core_trans_cfg__
`define __dau_core_trans_cfg__

class dau_core_trans_cfg extends uvm_report_object;
	rand dau_core_sub_trans    m_sub_trans[5];
	rand bit[1-1:0]  crop_cycle_en;
	rand bit[1-1:0]  crop_line_en;
	rand bit[16-1:0] crop_input_cycle_max;
	rand bit[16-1:0] crop_input_line_max;
	rand bit[16-1:0] crop_cycle_max;
	rand bit[16-1:0] crop_line_max;

	/*internel use*/
	rand bit[31:0]   icycles_m1;
	rand bit[31:0]   ocycles_m1;
	rand bit[15:0]   tran_N0;
	rand bit[15:0]   tran_N1;
	rand bit[15:0]   tran_N2;
	rand bit[15:0]   tran_N3;
	rand bit[15:0]   tran_N4;
	rand bit         trans_en;
	rand bit[15:0]   batchNum;
	rand bit[16-1:0] crop_output_cycle_num;
	rand bit[16-1:0] crop_output_line_num;
	rand policy_base#(dau_core_trans_cfg) policy[$];
	
	`uvm_object_utils_begin(dau_core_trans_cfg)
	    `uvm_field_sarray_object(m_sub_trans , UVM_DEFAULT)
	    `uvm_field_int(crop_cycle_en         , UVM_DEFAULT)
	    `uvm_field_int(crop_line_en          , UVM_DEFAULT)
	    `uvm_field_int(crop_input_cycle_max  , UVM_DEFAULT)
	    `uvm_field_int(crop_input_line_max   , UVM_DEFAULT)
	    `uvm_field_int(crop_cycle_max        , UVM_DEFAULT)
	    `uvm_field_int(crop_line_max         , UVM_DEFAULT)
	    `uvm_field_int(icycles_m1            , UVM_DEFAULT)
	    `uvm_field_int(ocycles_m1            , UVM_DEFAULT)
	    `uvm_field_int(tran_N0               , UVM_DEFAULT)
	    `uvm_field_int(tran_N1               , UVM_DEFAULT)
	    `uvm_field_int(tran_N2               , UVM_DEFAULT)
	    `uvm_field_int(tran_N3               , UVM_DEFAULT)
	    `uvm_field_int(tran_N4               , UVM_DEFAULT)
	    `uvm_field_int(trans_en              , UVM_DEFAULT)
	    `uvm_field_int(batchNum              , UVM_DEFAULT)
	    `uvm_field_int(crop_output_cycle_num , UVM_DEFAULT)
	    `uvm_field_int(crop_output_line_num  , UVM_DEFAULT)
	`uvm_object_utils_end

	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	extern function new(string name = "dau_core_trans_cfg");
	extern virtual function void add_policy(policy_base#(dau_core_trans_cfg) p);
	extern virtual function dau_core_trans_cfg_t gen_c_cfg();
	extern virtual function void policy_reset();
endclass : dau_core_trans_cfg 

function dau_core_trans_cfg::new(string name = "dau_core_trans_cfg");
	string inst_name;
    super.new(name);

	foreach(m_sub_trans[i])   begin 
        inst_name = $sformatf("m_sub_trans_%0d",i);
        m_sub_trans[i]=dau_core_sub_trans::type_id::create(inst_name);
    end
endfunction 

function void dau_core_trans_cfg::add_policy(policy_base#(dau_core_trans_cfg) p);
    policy.push_back(p);
endfunction 

function dau_core_trans_cfg_t dau_core_trans_cfg::gen_c_cfg();
	foreach(m_sub_trans[i]) 
		gen_c_cfg.sub_trans[i]     = this.m_sub_trans[i].gen_c_cfg();              
	gen_c_cfg.crop_cycle_en        = this.crop_cycle_en         ;              
	gen_c_cfg.crop_line_en         = this.crop_line_en          ;              
	gen_c_cfg.crop_input_cycle_max = this.crop_input_cycle_max  ;              
	gen_c_cfg.crop_input_line_max  = this.crop_input_line_max   ;              
	gen_c_cfg.crop_cycle_max       = this.crop_cycle_max        ;              
	gen_c_cfg.crop_line_max        = this.crop_line_max         ;              
endfunction

function void dau_core_trans_cfg::policy_reset();
    this.policy.delete();
endfunction 

`endif//__dau_core_trans_cfg__
