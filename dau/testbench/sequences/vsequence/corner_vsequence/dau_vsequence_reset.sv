`ifndef __dau_vsequence_Reset__
`define __dau_vsequence_Reset__
class npu_dau_Reset_policy extends npu_dau_cfg_policy_base;
	function new(string name = "npu_dau_Reset_policy");
        super.new(name);
    endfunction 

	constraint c_npu_dau_RdmaCrcError_policy{
		item.m_dau_core.icycles_m1 < 100;
		item.m_dau_core.ocycles_m1 < 100;
	}
endclass

class dau_vsequence_Reset extends dau_vsequence_RandFunc_cfg;

	`uvm_object_utils(dau_vsequence_Reset)
	
	function new(string name = "dau_vsequence_Reset");
	  super.new(name);
	endfunction

		function void cfg_add_policy(npu_dau_cfg cfg,policy_info PolicyInfo,int frame_id=0);
		npu_dau_Reset_policy   m_npu_dau_Reset_policy;
		policy_queue#(policy_handler) p;

		super.cfg_add_policy(cfg,PolicyInfo,frame_id);

		m_npu_dau_Reset_policy = new("m_npu_dau_Reset_policy");
		p = new();
		p.put(m_npu_dau_Reset_policy);
		cfg.add_policy(p);
	endfunction

endclass:dau_vsequence_Reset

`endif//__dau_vsequence_Reset__
