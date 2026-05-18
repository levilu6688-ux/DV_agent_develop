`ifndef __dau_vsequence_Padding_Top__
`define __dau_vsequence_Padding_Top__
class npu_dau_Padding_Top_policy extends npu_dau_cfg_policy_base;
	int frame_id;
	function new(string name = "npu_dau_Padding_Top_policy");
        super.new(name);
    endfunction 

	constraint c_npu_dau_Padding_Top_policy{
		if(frame_id==0){
			item.m_dau_core.m_padding_cfg.padding_en   == 1;
			item.m_dau_core.m_padding_cfg.top_line[14] == 1;
		}
		else{
			item.m_dau_core.m_padding_cfg.padding_en   == 1;
			item.m_dau_core.icycles_m1 < 100;
			item.m_dau_core.ocycles_m1 < 100;
		}
	}
	function void set_policy(int id0=0,int id1=0,int id2=0);
		this.frame_id = id0;
    endfunction
endclass

class dau_vsequence_Padding_Top extends dau_vsequence_job_base;

	`uvm_object_utils(dau_vsequence_Padding_Top)
	
	function new(string name = "dau_vsequence_Padding_Top");
	  super.new(name);
	endfunction
	
	constraint c_frame_num{
		frame_num == 2;
	}

	function void cfg_add_policy(npu_dau_cfg cfg,policy_info PolicyInfo,int frame_id=0);
		npu_dau_Padding_Top_policy  m_npu_dau_Padding_Top_policy;
		policy_queue#(policy_handler)  p;

		super.cfg_add_policy(cfg,PolicyInfo,frame_id);

		m_npu_dau_Padding_Top_policy = new("m_npu_dau_Padding_Top_policy");
		m_npu_dau_Padding_Top_policy.set_policy(frame_id);
		p = new();
		p.put(m_npu_dau_Padding_Top_policy);
		cfg.add_policy(p);
	endfunction

endclass:dau_vsequence_Padding_Top

`endif//__dau_vsequence_Padding_Top__
